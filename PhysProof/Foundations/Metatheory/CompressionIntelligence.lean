/- @dashboard
id: compression_intelligence
label: Compression Is Intelligence (series thesis audit)
phase: 10
difficulty: medium
blocks:
blockedBy: shannon_entropy, cross_entropy_kl, source_coding, loss_uniqueness, kolmogorov_complexity, algorithmic_probability
witness_level: intended
domain: information_theory
desc: 3Blue1Brown's "Compression is Intelligence" series compiled into a machine-checkable register-sort — Part 1 "Reinventing Entropy" (8 claims, s614) plus Part 2 "But what is cross-entropy?" (9 claims, s735) — 17 claims across five dispositions. Series distribution 9 provenInHouse / 3 trueIdentityModelingClaim / 2 statedCorrespondence / 2 empiricallyCorrelated / 1 permanentGap. Part-2 genuine anchors: the mismatched-code bracket, the Gibbs equality case, exact asymmetry witnesses (3≠4, 243≠256), the one-hot collapse, the forced-log characterization (both directions), the CE↔KL same-minimizer ponder, and the robot walk at exactly 21/8 bits. Three permanent honest-gap sorrys carry the philosophy, unchanged — Part 2 added NONE, and that is a finding.
relevance: Threads "compression is intelligence" into the It-from-Bit / algorithmic-probability arc. Part 2 is MORE provable than Part 1 (5/9 vs 4/8 genuine): the sequel's center of mass is mathematics (why cross-entropy, why the log, what KL is), and the one slogan-level claim (training-is-compression) is honestly sorted as correspondence with its substance deferred — by the video itself — to Part 3 (arithmetic coding, a named in-house build target).
diffRationale: Inductive EntropyClaim (8) + CrossEntropyClaim (9) + ClaimDisposition (5) + two classifiers + 17 rfl-exhibits citing genuine theorems + per-part and series omnibus distributions (by decide) + 3 permanent honest-gap sorrys. Zero axioms; three permanent sorrys by design.
ref: Shannon, Bell Syst. Tech. J. 27 (1948); Kraft (1949); McMillan (1956); Kullback & Leibler (1951); Solomonoff (1964); Good (1952); Hutter, Universal AI (2005); Benedetto, Caglioti & Loreto, PRL 88, 048702 (2002); Hinton, Vinyals & Dean (2015); Delétang et al. (2023); Huang et al. (2024); 3Blue1Brown, "Reinventing Entropy" (2026); 3Blue1Brown, "But what is cross-entropy?" (2026)
url: https://physproof.thisness.us/compression-intelligence
links:
  - Compression Is Intelligence, Compiled (paper) | https://physproof.thisness.us/compression-intelligence | paper
  - 3Blue1Brown, Reinventing Entropy (video, Part 1) | https://www.youtube.com/watch?v=l6DKRf-fAAM | video
  - 3Blue1Brown, But what is cross-entropy? (video, Part 2) | https://www.youtube.com/watch?v=GlYgs6v2YfU | video
  - Benedetto, Caglioti & Loreto 2002: Language Trees and Zipping | https://doi.org/10.1103/PhysRevLett.88.048702 | paper
  - Hinton, Vinyals & Dean 2015: Distilling the Knowledge in a Neural Network | https://arxiv.org/abs/1503.02531 | paper
  - Algorithmic Probability (Solomonoff prior) | https://physproof.thisness.us/ | node
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-23
-/

/- NARRATIVE
This module compiles 3Blue1Brown's "Compression is Intelligence" SERIES into a
machine-checkable register-sort: Part 1, "Reinventing Entropy" (compiled s614,
eight claims), and — since session 735 — Part 2, "But what is cross-entropy?"
(published 2026-07-16, nine claims). Part 2's sort is the sequel's report card:
5 of 9 claims are provenInHouse (vs 4 of 8 in Part 1) because the sequel's
center of mass is mathematics — the mismatched-code reading of cross-entropy
becomes the exact bracket crossEntropy_coding_theorem with the robot walk at
21/8 bits; the "one key point" (minimum at q = p, minimum value H(p)) becomes
the two-sided equality case klDivD_eq_zero_iff that V1.0 had recorded as
"classical, not formalized"; asymmetry gets kernel-decided witnesses (3 ≠ 4,
243 ≠ 256); the Lagrange-multiplier scene becomes the exact two-direction
characterization loss_forced_to_log / negLog_chordMinAtTruth ("only
logarithms"); and the distillation ponder is answered by the same-minimizer
theorem. Two claims are trueIdentityModelingClaim (the identity halves proved:
one-hot collapse, CE↔KL equivalence; the "this is what trains/teaches a model"
halves are ML practice, not theorems). One is empiricallyCorrelated (the
Benedetto–Caglioti–Loreto zipping phylogeny, PRL 2002). One is
statedCorrespondence: "training LLMs is compression" — the video ITSELF defers
its substance (arithmetic coding) and the head-on slogan assessment to Part 3,
so the honest sort is correspondence-with-a-named-build-target, not proof.
Part 2 adds NO new permanent sorrys — a finding in itself: the three V1.0
permanent admissions (below) continue to carry the philosophical weight for
the whole series. The original Part-1 material follows unchanged.

Part 1: this module compiles 3Blue1Brown's "Reinventing Entropy | Compression &
Intelligence" into a machine-checkable register-sort of the video's
claims. It defines inductive EntropyClaim (eight claims, in lesson order) and
ClaimDisposition (five registers) and a total classifyEntropyClaim. Four claims —
entropy is expected surprisal, entropy is the compression limit (source-coding
theorem), Kraft bounds code lengths, and cross-entropy upper-bounds entropy
(Gibbs) — are provenInHouse: they are GENUINELY proved, sorry-free and axiom-free,
in the new PhysProof/Foundations/InformationTheory/ subtree (ShannonEntropy,
CrossEntropyKL, SourceCoding), and this module restates those theorems as
typechecking examples so the citations are not merely docstrings. The
cross-entropy-is-the-pretraining-loss claim is a trueIdentityModelingClaim: the
identity H(p,q) = H(p) + D_KL(p‖q) is a theorem (crossEntropy_eq_H_add_kl), but
"this is what trains an LLM" is a modeling claim about machine learning, not a
theorem about minds. "Compression is intelligence" is a statedCorrespondence — a
TAUTOLOGY OF CONSTRUCTION, as with RevElephantTaxonomy and ChiangTest: the
classifier is DEFINED to produce these dispositions, so the eight rfl-exhibits
carry no surprise. The closest genuine content behind the slogan is
solomonoff_dominance (the universal prior out-predicts every computable model),
cited but not claimed as the slogan's proof. Grant himself hedges the slogan
("the safer claim is that the mathematics of compression is bizarrely relevant to
AI"), and so do we. Scaling-approaches-the-entropy-floor is empiricallyCorrelated:
Shannon's ~1 bit/char estimate (1951) and the modern empirics (Delétang 2023,
Huang 2024), evidence not theorem. The optimal-compressor-is-ideal claim is a
permanentGap, because the Kolmogorov-optimal compressor is classically
uncomputable (in-house anchor K_not_computable proves the weaker fact that K is
not a function of string length). The three PERMANENT honest-gap
sorrys — compression_is_not_understanding, optimal_compressor_unrealizable,
loss_minimization_is_not_agency — are tagged compression-intelligence /
permanent-by-design / DO NOT DISCHARGE, following the HonestGaps/ChiangTest idiom.
CANDID NOTE (corrected by source audit 2026-06-11, s646): the audit found the
original ∀-forms of gaps 1 and 3 were FALSE — refutable at any subsingleton α,
since FinDist (Fin 1) has exactly one element, making "understands p ∧ ∃ r,
¬ understands r" unsatisfiable while the hypotheses held — so both now carry an
explicit non-degeneracy hypothesis (∃ r₀, r₀ ≠ p). With that fix all three literal
Props are TRUE but provable with degenerate witnesses (understands := (· = p);
attainsOptimum := (· = const 0), const 0 ≠ const 1 on the FinDist-forced-nonempty
α; bearsAgency := (· = p)) — disclosed per-theorem. The intended semantic claims —
"understanding", "the optimal-compression ideal", "agency" — are not formalizable
here; they live in this prose and the docstrings, and each sorry marks the
intended claim as open, not the literal one (the s573 vacuous-existential-sorry
trap, named in-module). The statements remain syntactically non-vacuous, so the
syntactic detect-vacuous / detect-exfalso scanners pass them. Status:
zero axioms; three permanent sorrys by design; the substantive sorry-free
declarations are assert_no_sorry + assert_pure_kernel guarded.
-/

/- PLAIN
Imagine sorting a famous YouTuber's bold statements into five labeled trays — "we proved this," "the math is real but the story around it isn't," "this is just a name we gave it," "the data agrees but it's not proven," and "honestly, still an open question." This file does exactly that for the two-part claim that **compression is intelligence** — seventeen statements across both videos. From Part 1, four hard math facts about squeezing information land in the green proved tray. From Part 2 (sorted here in session 735), five more join them: what a wrong codebook really costs, that only a perfect match avoids waste, that the waste is direction-dependent, that the checker's grading curve HAS to be the logarithm, and that the "wasted bits" difference is exactly the famous KL divergence. Three statements (that good compression means real understanding, that a perfect compressor is buildable, and that minimizing error makes something an agent) stay deliberately parked in the red open-question tray — the sequel gave no reason to move them, and none were added.
confidence: 84
breaks: the colored trays look like neutral filing, but they hide that the green tray holds genuine theorems while the red tray's gaps are deliberate permanent admissions (not pending work) and the slogan-trays (both parts) are true only because the sorter was defined that way.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="12" r="4.5" stroke="var(--text2)"/>
  <polygon points="38,9.5 38,14.5 43,12" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="38" y1="15" x2="11" y2="53" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="39" y1="16" x2="25.5" y2="53" stroke="var(--text2)"/>
  <line x1="40" y1="16.5" x2="40.5" y2="53" stroke="var(--text2)"/>
  <line x1="41" y1="16" x2="55.5" y2="53" stroke="var(--amber)"/>
  <line x1="42" y1="15" x2="70" y2="53" stroke="var(--red)"/>
  <polyline points="5,54 5,70 16,70 16,54" stroke="var(--green)"/>
  <polyline points="20,54 20,70 31,70 31,54" stroke="var(--text2)"/>
  <polyline points="35,54 35,70 46,70 46,54" stroke="var(--text2)"/>
  <polyline points="50,54 50,70 61,70 61,54" stroke="var(--amber)"/>
  <polyline points="65,54 65,70 76,70 76,54" stroke="var(--red)"/>
  <polyline points="7.5,62.5 10,66 13.5,59.5" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="70.5" cy="63" r="3.2" stroke="var(--red)" stroke-dasharray="2 2"/>
</svg>
-/

import PhysProof.Foundations.InformationTheory.ShannonEntropy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import PhysProof.Foundations.InformationTheory.SourceCoding
import PhysProof.Foundations.InformationTheory.LossUniqueness
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity
import PhysProof.Foundations.AlgorithmicInfo.AlgorithmicProbability
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.CompressionIntelligence

3Blue1Brown's *Compression is Intelligence* series compiled into a
machine-checkable register-sort: Part 1, *Reinventing Entropy* (s614), and
Part 2, *But what is cross-entropy?* (s735). The companion prose paper is
*Compression Is Intelligence, Compiled* (`Papers/compression-intelligence/`,
V2.0). Series distribution across 17 claims: **9 provenInHouse ·
3 trueIdentityModelingClaim · 2 statedCorrespondence ·
2 empiricallyCorrelated · 1 permanentGap** (`series_claims_audit`), with
exactly three permanent honest-gap sorrys — none added by Part 2.

## The eight claims and their dispositions

| Claim                          | Disposition                | Anchor |
|--------------------------------|----------------------------|--------|
| `entropyIsExpectedSurprisal`   | `provenInHouse`            | `ShannonEntropy.H_eq_expected_surprisal`, `H_nonneg` |
| `entropyIsCompressionLimit`    | `provenInHouse`            | `SourceCoding.source_coding_theorem`, `entropy_le_expected_length` |
| `kraftBoundsCodeLengths`       | `provenInHouse`            | `SourceCoding.shannonCode_kraft_admissible`; `KraftInequalityHolds` |
| `crossEntropyUpperBoundsEntropy` | `provenInHouse`          | `CrossEntropyKL.gibbs_inequality`, `klDivD_nonneg` |
| `crossEntropyIsPretrainingLoss`| `trueIdentityModelingClaim`| `crossEntropy_eq_H_add_kl` (identity); "is the loss" is a model |
| `compressionIsIntelligence`    | `statedCorrespondence`     | tautology of construction; `solomonoff_dominance` |
| `optimalCompressorIsIdeal`     | `permanentGap`             | `K_not_computable`; `optimal_compressor_unrealizable` |
| `scalingApproachesEntropyFloor`| `empiricallyCorrelated`    | Delétang 2023, Huang 2024; Shannon 1951 |

Distribution: **4 provenInHouse · 1 trueIdentityModelingClaim · 1 statedCorrespondence
· 1 empiricallyCorrelated · 1 permanentGap.** The headline thesis is that
distribution: *most of the video's hard claims are genuinely proved here*, and the
philosophical slogan is honestly sorted as correspondence plus three open gaps.

## Reading guide — what "theorem" means here

**Every `*_exhibit` theorem is a tautology of construction.** `classifyEntropyClaim`
is *defined* to map each claim to the disposition below; the eight `rfl`-exhibits
reduce to `rfl`. This is the same "compiled prose, not proved correspondence" move
as `RevElephantTaxonomy`/`ChiangTest` — see **heartbeat 85**.

What is NOT a tautology: the four `provenInHouse` claims are backed by GENUINE
theorems in the `InformationTheory/` subtree, restated as typechecking `example`s
below. The three **permanent honest-gap sorrys** mark the open gaps, but their
literal Props are provable with degenerate witnesses (audit 2026-06-11 — see the
Policy section below), so the gap content lives in their docstrings and prose. A
reader who stops at a green `theorem` keyword will over-read the classifier and
under-read the gaps.

## Policy: the three sorrys are PERMANENT (HonestGaps.lean idiom)

Typed `sorry`, not `axiom`, so they stay visible in `.sorry-db`, carrying the
`permanent` status. Tagged `compression-intelligence` / `permanent-by-design` /
`DO NOT DISCHARGE`.

CANDID (corrected by audit 2026-06-11, s646): the audit found the original
∀-forms of gaps 1 and 3 **false** (refutable at subsingleton `α`, where
`FinDist (Fin 1)` has exactly one element); both now carry an explicit
non-degeneracy hypothesis `(∃ r₀, r₀ ≠ p)`. With that fix, all three literal
Props are true but **provable with degenerate witnesses** (named in each
docstring) — not open formal problems. The intended semantic claims (about
"understanding", the "optimal-compression ideal", "agency") are not
formalizable in this vocabulary; each sorry is the permanent symbolic marker
of the *intended* claim being open, not the literal one. Discharging a sorry
with the degenerate witnesses would remove the marker without closing the gap.
-/

namespace PhysProof.Metatheory.Compression

open PhysProof.InformationTheory

/-! ## The eight claims and the five dispositions -/

/-- The eight claims the video makes, in lesson order. Each carries no payload;
    the content is the constructor docstring and the exhibit citation. -/
inductive EntropyClaim
  /-- Entropy `H = ∑ pᵢ·(-log pᵢ)` is the average information (surprisal) per
      symbol (video 25:05–27:35). -/
  | entropyIsExpectedSurprisal
  /-- Entropy is the limit of compression: no code beats `H` and you can get
      arbitrarily close — the noiseless coding theorem (video 28:31–29:11). -/
  | entropyIsCompressionLimit
  /-- A prefix-free code of length `ℓᵢ` consumes `2^(-ℓᵢ)` of the code space; the
      allocations cannot overflow — Kraft–McMillan (video 08:03–09:59). -/
  | kraftBoundsCodeLengths
  /-- Cross-entropy upper-bounds entropy, with equality when the model matches
      the source (converse classical, not formalized) — Gibbs (video 30:51
      teaser; Part 2 substance). -/
  | crossEntropyUpperBoundsEntropy
  /-- The LLM pre-training objective IS cross-entropy / next-token NLL between the
      data distribution and the model (video 00:50–01:38). -/
  | crossEntropyIsPretrainingLoss
  /-- "Compression is intelligence" — the headline slogan, explicitly hedged by
      Grant as hard to judge rigorously (video 01:55–02:14). -/
  | compressionIsIntelligence
  /-- Prediction and compression are equivalent; the optimal compressor IS the
      optimal predictor / best model of the source (video 01:12, 24:04). -/
  | optimalCompressorIsIdeal
  /-- A good enough model approaches the entropy floor (~1 bit/char for English);
      modern LLMs get close in practice (video 30:10–30:51). -/
  | scalingApproachesEntropyFloor
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The five registers a claim can land in under honest scrutiny. -/
inductive ClaimDisposition
  /-- A genuine, sorry-free in-house theorem (InformationTheory/ or AlgorithmicInfo/). -/
  | provenInHouse
  /-- The mathematics is a theorem; the surrounding "is the loss / is a mind"
      reading is a modeling claim, not proved here. -/
  | trueIdentityModelingClaim
  /-- A taxonomy label — a tautology of construction, content in the citations. -/
  | statedCorrespondence
  /-- Modern empirical evidence (Delétang/Huang), correlation not theorem. -/
  | empiricallyCorrelated
  /-- Genuinely open; recorded as a permanent honest-gap sorry below. -/
  | permanentGap
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The audit classifier. TAUTOLOGY OF CONSTRUCTION: this `def` is the content-free
    skeleton; the weight is in the `*_exhibit` docstrings, the `provenInHouse`
    examples, and the three permanent sorrys. -/
def classifyEntropyClaim : EntropyClaim → ClaimDisposition
  | .entropyIsExpectedSurprisal    => .provenInHouse
  | .entropyIsCompressionLimit     => .provenInHouse
  | .kraftBoundsCodeLengths        => .provenInHouse
  | .crossEntropyUpperBoundsEntropy => .provenInHouse
  | .crossEntropyIsPretrainingLoss => .trueIdentityModelingClaim
  | .compressionIsIntelligence     => .statedCorrespondence
  | .optimalCompressorIsIdeal      => .permanentGap
  | .scalingApproachesEntropyFloor => .empiricallyCorrelated

/-! ## The provenInHouse claims, restated as genuine theorems (NOT tautologies)

These `example`s typecheck against the actual in-house theorems, so the four
`provenInHouse` verdicts are backed by real mathematics, not just docstrings. -/

/-- Claim 1 backing: entropy is expected surprisal and is nonnegative. -/
example {α : Type} [Fintype α] (p : FinDist α) :
    H p = ∑ i, p.prob i * infoContent p i ∧ 0 ≤ H p :=
  ⟨H_eq_expected_surprisal p, H_nonneg p⟩

/-- Claim 2 backing: the noiseless source-coding theorem (achievability) and its
    converse (no Kraft-admissible code beats the entropy). -/
example {α : Type} [Fintype α] (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    (∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧ Hb p ≤ L p ℓ ∧ L p ℓ < Hb p + 1) ∧
    (∀ ℓ : α → ℕ, kraftAdmissible ℓ → Hb p ≤ L p ℓ) :=
  ⟨source_coding_theorem p hp, fun ℓ h => entropy_le_expected_length p ℓ h⟩

/-- Claim 3 backing: the Shannon code is Kraft-admissible. -/
example {α : Type} [Fintype α] (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    kraftAdmissible (shannonCode p) :=
  shannonCode_kraft_admissible p hp

/-- Claim 4 backing: cross-entropy upper-bounds entropy (Gibbs). -/
example {α : Type} [Fintype α] (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    H p ≤ crossEntropy p q :=
  gibbs_inequality p q hq

/-- Claim 5 backing (the IDENTITY half only — the modeling claim is not proved):
    cross-entropy decomposes as entropy plus divergence. -/
example {α : Type} [Fintype α] (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    crossEntropy p q = H p + klDivD p q :=
  crossEntropy_eq_H_add_kl p q hq

/-! ## The eight exhibits (one `rfl` per claim; content in the docstrings) -/

/-- **Claim 1 — entropy is expected surprisal → proven in house.**
    `H p = ∑ pᵢ·infoContent` and `0 ≤ H ≤ log n` are genuine theorems in
    `ShannonEntropy.lean` (`H_eq_expected_surprisal`, `H_nonneg`, `H_le_log_card`),
    restated above. The video's "average information per symbol" is, in-house, a
    sum of `Real.negMulLog`. -/
theorem entropyIsExpectedSurprisal_exhibit :
    classifyEntropyClaim .entropyIsExpectedSurprisal = .provenInHouse := rfl

/-- **Claim 2 — entropy is the compression limit → proven in house.**
    Shannon's noiseless coding theorem `H ≤ L < H+1` is genuine in
    `SourceCoding.lean`: achievability (`source_coding_theorem`, witnessed by the
    Shannon code `⌈-log₂ pᵢ⌉`) AND the converse (`entropy_le_expected_length`, no
    Kraft-admissible code beats `H`, via the in-house Gibbs inequality). Both
    restated above. -/
theorem entropyIsCompressionLimit_exhibit :
    classifyEntropyClaim .entropyIsCompressionLimit = .provenInHouse := rfl

/-- **Claim 3 — Kraft bounds code lengths → proven in house.**
    `shannonCode_kraft_admissible` proves `∑ (1/2)^ℓᵢ ≤ 1` for the Shannon code;
    the general Kraft–McMillan inequality is the project's existing
    `KraftInequalityHolds` (`AlgorithmicProbability.lean`), of which
    `kraftAdmissible` is the `Fintype` specialization. The video's "consuming half
    the code space" is exactly `(1/2)^ℓ ≤ pᵢ`. -/
theorem kraftBoundsCodeLengths_exhibit :
    classifyEntropyClaim .kraftBoundsCodeLengths = .provenInHouse := rfl

/-- **Claim 4 — cross-entropy upper-bounds entropy → proven in house.**
    `gibbs_inequality` (`CrossEntropyKL.lean`): `H(p) ≤ H(p,q)`, the slack being
    `D_KL(p‖q) ≥ 0` (`klDivD_nonneg`). This is the floor the video says the
    pre-training loss bottoms out at. -/
theorem crossEntropyUpperBoundsEntropy_exhibit :
    classifyEntropyClaim .crossEntropyUpperBoundsEntropy = .provenInHouse := rfl

/-- **Claim 5 — cross-entropy is the pre-training loss → true identity, modeling
    claim.** The identity `H(p,q) = H(p) + D_KL(p‖q)` is the genuine theorem
    `crossEntropy_eq_H_add_kl` (restated above). But "and this is what trains a
    language model" is a faithful description of ML practice (next-token NLL), not
    a theorem about cognition. The math is proved; the modeling reading is not the
    subject of a proof. -/
theorem crossEntropyIsPretrainingLoss_exhibit :
    classifyEntropyClaim .crossEntropyIsPretrainingLoss = .trueIdentityModelingClaim := rfl

/-- **Claim 6 — "compression is intelligence" → stated correspondence.**
    TAUTOLOGY OF CONSTRUCTION: `classifyEntropyClaim` is DEFINED to return
    `statedCorrespondence` here. The slogan is sorted, not proved — and Grant
    himself hedges it (01:55: "as stated, that's a hard claim to judge rigorously …
    the safer claim would be that the mathematical theory of compression is
    bizarrely relevant to artificial intelligence"). The closest GENUINE content
    behind the slogan is `solomonoff_dominance` (`AlgorithmicProbability.lean`): the
    universal prior out-predicts every computable model — the rigorous shadow of
    "the best compressor is the best predictor". (Witness-depth note: in-house,
    the dominance bound is the defining computability field `dominated_by_prior`
    of `ComputableMeasure`, and `solomonoff_dominance` extracts it with the
    explicit constant 2^{-k}; the lower-semicomputability hard part is
    unformalized — see the field's docstring in `AlgorithmicProbability.lean`.)
    That theorem is cited, not claimed as the slogan's proof. -/
theorem compressionIsIntelligence_exhibit :
    classifyEntropyClaim .compressionIsIntelligence = .statedCorrespondence := rfl

/-- **Claim 7 — the optimal compressor is the ideal → permanent gap.**
    Prediction and compression are equivalent, so "intelligence = optimal
    compression" names the Kolmogorov-optimal compressor. But that compressor is
    classically UNCOMPUTABLE; the proven in-house math half, `K_not_computable`
    (`KolmogorovComplexity.lean`), is the weaker fact that K is not even a
    function of string length (full halting-reduction uncomputability
    unformalized). The gap is the thesis-level leap from "uncomputable optimum" to
    "intelligence is approaching it" — recorded as the permanent sorry
    `optimal_compressor_unrealizable` below. -/
theorem optimalCompressorIsIdeal_exhibit :
    classifyEntropyClaim .optimalCompressorIsIdeal = .permanentGap := rfl

/-- **Claim 8 — scaling approaches the entropy floor → empirically correlated.**
    Shannon estimated English at ~1 bit/char (1951, the Betty-guessing experiment);
    modern work shows LLMs are general-purpose compressors (Delétang et al. 2023,
    *Language Modeling Is Compression*) and that benchmark "intelligence" is roughly
    linear in compression ratio (Huang et al. 2024). This is evidence, sorted as
    `empiricallyCorrelated`, not asserted as a theorem. A `Validation/` Measurement
    comparing measured LLM bits-per-character against Shannon's ~1 bit/char entropy
    estimate is a candidate future artifact — not yet built. -/
theorem scalingApproachesEntropyFloor_exhibit :
    classifyEntropyClaim .scalingApproachesEntropyFloor = .empiricallyCorrelated := rfl

/-! ## Omnibus distribution (the §4 thesis) -/

/-- All eight claims, in lesson order. -/
def allEntropyClaims : List EntropyClaim :=
  [ .entropyIsExpectedSurprisal, .entropyIsCompressionLimit, .kraftBoundsCodeLengths,
    .crossEntropyUpperBoundsEntropy, .crossEntropyIsPretrainingLoss,
    .compressionIsIntelligence, .optimalCompressorIsIdeal, .scalingApproachesEntropyFloor ]

/-- **The register-sort distribution IS the paper's thesis.**
    4 provenInHouse · 1 trueIdentityModelingClaim · 1 statedCorrespondence ·
    1 empiricallyCorrelated · 1 permanentGap. -/
theorem compression_claims_audit :
    (allEntropyClaims.filter (fun c => classifyEntropyClaim c == .provenInHouse)).length = 4 ∧
    (allEntropyClaims.filter (fun c => classifyEntropyClaim c == .trueIdentityModelingClaim)).length = 1 ∧
    (allEntropyClaims.filter (fun c => classifyEntropyClaim c == .statedCorrespondence)).length = 1 ∧
    (allEntropyClaims.filter (fun c => classifyEntropyClaim c == .empiricallyCorrelated)).length = 1 ∧
    (allEntropyClaims.filter (fun c => classifyEntropyClaim c == .permanentGap)).length = 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## The three permanent honest-gap sorrys (HonestGaps.lean idiom)

These mark the three open gaps behind the slogan. Tagged
`compression-intelligence`, `permanent-by-design`, `DO NOT DISCHARGE`. Typed
`sorry`, not `axiom`. CANDID (corrected by audit 2026-06-11, s646): the original
∀-forms of gaps 1 and 3 were FALSE at subsingleton `α` and now carry an explicit
non-degeneracy hypothesis; all three literal Props are provable with degenerate
witnesses (named in each docstring). The sorrys mark the *intended* semantic
claims as open, not the literal ones — the intended claims live in prose. -/

/-- **Gap 1 — compression is not understanding. PERMANENT honest-gap sorry.**

    The shape: for a source `p` that a model `q` compresses near-optimally, closure
    would exhibit an "understands" predicate holding of `p` and discriminating it
    from a source it does not understand — i.e. semantic grounding distinct from
    predictive accuracy. Matching the entropy floor (low cross-entropy) does not
    yield it; the video itself worries (18:13, 20:48) what the *true* probabilities
    of language even are. "Understanding" is not formalized here; the sorry is the
    admission that compression does not supply it.

    CANDOR (audit 2026-06-11, s646). The original form — without the
    `(∃ r₀, r₀ ≠ p)` hypothesis — was FALSE: for `α := Fin 1` the type
    `FinDist (Fin 1)` has exactly one element (`sum_one` pins `prob ≡ 1`),
    so `understands p ∧ ∃ r, ¬ understands r` was unsatisfiable while the
    hypotheses held. The non-degeneracy hypothesis below repairs that. The
    repaired Prop is provable with the degenerate witness
    `understands := (· = p)`, `r := r₀` — the typed vocabulary cannot
    express semantic grounding, so the admission lives in this prose. The
    `sorry` is its symbolic permanent marker, not an open formal problem.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem compression_is_not_understanding :
    ∀ {α : Type} [Fintype α] (p q : FinDist α), (∀ i, 0 < q.prob i) →
      -- Non-degeneracy: the source space carries at least two distinct
      -- distributions (added s646; the unconditional form was false at
      -- subsingleton α — see CANDOR in the docstring).
      (∃ r₀ : FinDist α, r₀ ≠ p) →
      ∃ understands : FinDist α → Prop,
        understands p ∧ ∃ r : FinDist α, ¬ understands r := by
  sorry
  -- HONEST_OPEN_GAP (compression-intelligence). Permanent sorry. Do not discharge.
  -- Low cross-entropy is predictive accuracy, not semantic grounding.
  -- NOTE (audit 2026-06-11): restated — original was false at Fin 1; the
  -- repaired literal Prop is provable with degenerate witnesses; the sorry
  -- is symbolic — see the docstring CANDOR.

/-- **Gap 2 — the optimal compressor is unrealizable. PERMANENT honest-gap sorry.**

    The shape: closure would exhibit an `attainsOptimum` predicate marking a
    "Kolmogorov-optimal" length assignment as realized by some ideal code while
    failing of realizable ones. The Kolmogorov-optimal compressor is classically
    uncomputable; the proven in-house half, `K_not_computable`
    (`KolmogorovComplexity.lean`), is the weaker fact that K is not a function of
    string length. Either way,
    "intelligence = optimal compression" names an unreachable ideal. The sorry is
    the thesis-level admission that the ideal is not attained by any realizable
    system, only approached.

    CANDOR (audit 2026-06-11, s646): the literal Prop below is provable with
    degenerate witnesses — `attainsOptimum := (· = fun _ => 0)`,
    `ℓ_ideal := fun _ => 0`, `ℓ_real := fun _ => 1`, distinct because a
    `FinDist α` forces `α` nonempty. The typed vocabulary cannot express
    "Kolmogorov-optimal" or "realizable"; the admission lives in this prose
    and in `K_not_computable`. The `sorry` is its symbolic permanent marker,
    not an open formal problem.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem optimal_compressor_unrealizable :
    ∀ {α : Type} [Fintype α] (_p : FinDist α),
      -- This shape is a weak shadow: "Kolmogorov-optimal" and "realizable"
      -- are not formalizable here (see CANDOR in the docstring — the Prop
      -- closes with degenerate witnesses).
      ∃ (attainsOptimum : (α → ℕ) → Prop) (ℓ_ideal : α → ℕ),
        attainsOptimum ℓ_ideal ∧ ∃ ℓ_real : α → ℕ, ¬ attainsOptimum ℓ_real := by
  sorry
  -- HONEST_OPEN_GAP (compression-intelligence). Permanent sorry. Do not discharge.
  -- K is classically uncomputable (in-house: K_not_computable = not a function of length); the optimal compressor is an unreachable ideal.
  -- NOTE (audit 2026-06-11): literal Prop provable with degenerate
  -- witnesses; the sorry is symbolic — see the docstring CANDOR.

/-- **Gap 3 — loss minimization is not agency. PERMANENT honest-gap sorry.**

    The shape: closure would exhibit a `bearsAgency` predicate holding of a
    loss-minimizing system and failing of another — goal-bearing, liability-bearing
    agency distinct from a low cross-entropy value. Minimizing a cross-entropy
    objective is an objective, not an agent (parallels Chiang charge C7
    `moralAgencyNeedsLiability` and AWARENESS paper §4 Prop 4.6, which disclaims
    intentional agency). "Agency" is not formalized here; the sorry is the
    admission.

    CANDOR (audit 2026-06-11, s646). The original form — without the
    `(∃ r₀, r₀ ≠ p)` hypothesis — was FALSE at subsingleton `α`, exactly as
    in `compression_is_not_understanding` (the only `r : FinDist (Fin 1)` is
    `p` itself). The non-degeneracy hypothesis below repairs that. The
    repaired Prop is provable with the degenerate witness
    `bearsAgency := (· = p)`, `r := r₀` — the typed vocabulary cannot
    express goal-bearing, liability-bearing agency, so the admission lives
    in this prose. The `sorry` is its symbolic permanent marker, not an open
    formal problem.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem loss_minimization_is_not_agency :
    ∀ {α : Type} [Fintype α] (p : FinDist α),
      -- Non-degeneracy: at least two distinct distributions (added s646;
      -- the unconditional form was false at subsingleton α — see CANDOR
      -- in the docstring).
      (∃ r₀ : FinDist α, r₀ ≠ p) →
      ∃ bearsAgency : FinDist α → Prop,
        bearsAgency p ∧ ∃ r : FinDist α, ¬ bearsAgency r := by
  sorry
  -- HONEST_OPEN_GAP (compression-intelligence). Permanent sorry. Do not discharge.
  -- A cross-entropy objective is not a goal-bearing, liability-bearing agent.
  -- NOTE (audit 2026-06-11): restated — original was false at Fin 1; the
  -- repaired literal Prop is provable with degenerate witnesses; the sorry
  -- is symbolic — see the docstring CANDOR.

/-- Aggregate: the three permanent admissions of this module, on record. -/
def compressionPermanentGaps : List String :=
  [ "compression_is_not_understanding"   -- low cross-entropy ⇏ understanding
  , "optimal_compressor_unrealizable"    -- K classically uncomputable ⇒ ideal unreachable
  , "loss_minimization_is_not_agency" ]  -- minimizing loss ⇏ agency

/-! ## Part 2 (session 735): *But what is cross-entropy?*

3Blue1Brown published the series sequel on 2026-07-16 (video `GlYgs6v2YfU`,
33:51): cross-entropy from mismatched codes, the LLM pre-training loss, the
Lagrange-multiplier argument that only logarithms make truth-matching
optimal, distillation, and KL divergence. Session 735 ingested the full
transcript (`Papers/compression-intelligence/transcript-part2.md`), landed
the new mathematics in `InformationTheory/` (the Gibbs equality case, the
mismatched-code bracket, the forced-log characterization — see
`CrossEntropyKL.lean`, `SourceCoding.lean`, `LossUniqueness.lean`), and
extends the register-sort here with the sequel's nine claims.

## The nine Part-2 claims and their dispositions

| Claim                              | Disposition                | Anchor |
|------------------------------------|----------------------------|--------|
| `zippingRecoversLanguageTrees`     | `empiricallyCorrelated`    | Benedetto–Caglioti–Loreto, PRL 88, 048702 (2002) |
| `crossEntropyIsMismatchedCodeCost` | `provenInHouse`            | `crossEntropy_coding_theorem`; `robot_crossEntropyB` (= 21/8 exactly) |
| `crossEntropyMinimizedAtTruth`     | `provenInHouse`            | `klDivD_eq_zero_iff`, `crossEntropy_isLeast`, `gibbs_strict` |
| `crossEntropyIsAsymmetric`         | `provenInHouse`            | `crossEntropy_asymm_witness` (3 ≠ 4), `klDivD_asymm_witness` (243 ≠ 256) |
| `pretrainingLossIsAvgSurprisal`    | `trueIdentityModelingClaim`| `crossEntropy_dirac` (identity); "is what pre-training does" is a model |
| `onlyLogMakesTruthOptimal`         | `provenInHouse`            | `loss_forced_to_log`, `loss_forced_to_neg_log`, `negLog_chordMinAtTruth` |
| `distillationSoftensTheTarget`     | `trueIdentityModelingClaim`| `crossEntropy_isMinOn_iff_klDivD` (the ponder); "richer signal" is a model |
| `klIsWastedBits`                   | `provenInHouse`            | `klDivD_eq_crossEntropy_sub_H`, `klDivD_div_log_two`, `robot_wasted_bits` |
| `trainingLLMsIsCompression`        | `statedCorrespondence`     | video defers to Part 3; shadow: `crossEntropy_coding_theorem`, `solomonoff_dominance` |

Distribution: **5 provenInHouse · 2 trueIdentityModelingClaim ·
1 statedCorrespondence · 1 empiricallyCorrelated · 0 permanentGap.**

**Part 2 adds NO new permanent sorrys — and that is a finding.** The
sequel's claims are more mathematical than Part 1's: five of nine become
genuine kernel-checked theorems (vs four of eight in Part 1), and the one
slogan-level claim (`trainingLLMsIsCompression`) is the training-specific
face of Part 1's `compressionIsIntelligence`, whose philosophical weight is
already carried by the three permanent sorrys above. Duplicating those
admissions would dilute them; the V1.0 gaps continue to carry the load for
the whole series. The video itself postpones "assess 'compression is
intelligence' head-on" to Part 3 (29:51) — when Part 3 lands, THIS is the
seam where its claims (arithmetic coding, the sequence-level
predictor→compressor equivalence) get sorted. -/

/-- The nine claims of Part 2, in lesson order. Constructor docstrings carry
    the claim content; the exhibits carry the citations. -/
inductive CrossEntropyClaim
  /-- Gzip co-compression distance recovers the tree of language lineage
      (video 00:00–02:09; Benedetto–Caglioti–Loreto 2002). The video's own
      caveats: not literally two distributions, and gzip is far from the
      Shannon limit (13:52–14:34). -/
  | zippingRecoversLanguageTrees
  /-- Cross-entropy IS the expected bits-per-symbol of coding `p`-data with
      a code optimized for `q` — "if you've optimized a compression scheme
      around one context, how does it perform in another?" (05:41–08:08),
      with the robot walk costing exactly 2.625 bits (06:01). -/
  | crossEntropyIsMismatchedCodeCost
  /-- "The one key point about cross-entropy that I want you to remember":
      fixing `p`, `H(p,q)` attains its smallest value exactly at `q = p`,
      and that smallest value is `H(p)` (12:02–12:46). -/
  | crossEntropyMinimizedAtTruth
  /-- Order matters: swapping the roles of `p` and `q` changes the value
      (10:17); KL divergence likewise "is not exactly a difference … it's
      asymmetric" (32:37). -/
  | crossEntropyIsAsymmetric
  /-- The pre-training loss is the average information per token from the
      model's perspective — against a one-hot target "all of the zeros
      cancel most of the things out, and all you're left with is the
      negative log of the probability the model gives to the true next
      token" (17:22–21:17). -/
  | pretrainingLossIsAvgSurprisal
  /-- "If you want a loss function with the property that it's minimized
      only when the model matches the statistics of the data, your hand is
      forced. You actually have to use the negative log" — the
      Lagrange-multiplier scene (20:38–26:13, esp. 25:36–25:58). -/
  | onlyLogMakesTruthOptimal
  /-- Distillation trains a small model against the teacher's FULL
      distribution — cross-entropy of the student relative to the teacher —
      a much richer per-example signal than a one-hot target (26:13–28:06);
      ponder #3 asks what changes with KL instead (33:19). -/
  | distillationSoftensTheTarget
  /-- KL divergence is the difference between cross-entropy and entropy —
      "how many bits per symbol are you wasting by using a poorly optimized
      code" (31:35–32:37), 7/8 of a bit in the robot case (32:17). -/
  | klIsWastedBits
  /-- The reframe thesis: training LLMs is "not about next token prediction,
      but … about compression" — cross-entropy loss is "equivalent to
      training the model to be the best possible text compressor"
      (02:51, 29:30–29:51). The video explicitly defers the construction
      (arithmetic coding) and the head-on assessment to Part 3. -/
  | trainingLLMsIsCompression
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The Part-2 audit classifier. TAUTOLOGY OF CONSTRUCTION, as with
    `classifyEntropyClaim`: the weight is in the exhibits and the genuine
    theorems they cite. -/
def classifyCrossEntropyClaim : CrossEntropyClaim → ClaimDisposition
  | .zippingRecoversLanguageTrees     => .empiricallyCorrelated
  | .crossEntropyIsMismatchedCodeCost => .provenInHouse
  | .crossEntropyMinimizedAtTruth     => .provenInHouse
  | .crossEntropyIsAsymmetric         => .provenInHouse
  | .pretrainingLossIsAvgSurprisal    => .trueIdentityModelingClaim
  | .onlyLogMakesTruthOptimal         => .provenInHouse
  | .distillationSoftensTheTarget     => .trueIdentityModelingClaim
  | .klIsWastedBits                   => .provenInHouse
  | .trainingLLMsIsCompression        => .statedCorrespondence

/-! ### The Part-2 provenInHouse claims, restated as genuine theorems

These `example`s typecheck against the actual session-735 theorems, so the
five `provenInHouse` verdicts are backed by real mathematics. -/

/-- Claim 2 backing: the mismatched-code bracket — coding `p`-data with the
    `q`-Shannon code is Kraft-admissible and lands within one bit of the
    bits cross-entropy. -/
example {α : Type} [Fintype α] (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    ∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧
      crossEntropyB p q ≤ L p ℓ ∧ L p ℓ < crossEntropyB p q + 1 :=
  crossEntropy_coding_theorem p q hq

/-- Claim 2 backing, concrete: the robot walk costs exactly 21/8 = 2.625
    bits per symbol, as the video computes. -/
example : crossEntropyB robotNew robotOld = 21 / 8 ∧ Hb robotNew = 7 / 4 :=
  ⟨robot_crossEntropyB, robot_Hb⟩

/-- Claim 3 backing: the equality case (D_KL = 0 iff p = q) and the IsLeast
    packaging (H(p) is the least achievable cross-entropy, attained at
    q = p). -/
example {α : Type} [Fintype α] (p q : FinDist α) (hq : ∀ i, 0 < q.prob i)
    (hp : ∀ i, 0 < p.prob i) :
    (klDivD p q = 0 ↔ p = q) ∧
    IsLeast ((crossEntropy p) '' {r : FinDist α | ∀ i, 0 < r.prob i}) (H p) :=
  ⟨klDivD_eq_zero_iff p q hq, crossEntropy_isLeast p hp⟩

/-- Claim 4 backing: both asymmetry witnesses, strict. -/
example :
    crossEntropy skewCoin (uniformDist (Fin 2))
      < crossEntropy (uniformDist (Fin 2)) skewCoin ∧
    klDivD skewCoin (uniformDist (Fin 2))
      < klDivD (uniformDist (Fin 2)) skewCoin :=
  ⟨crossEntropy_asymm_witness, klDivD_asymm_witness⟩

/-- Claim 5 backing (the IDENTITY half only — "this is what pre-training
    does" is not proved): one-hot cross-entropy IS the negative log
    probability of the true token. -/
example {α : Type} [Fintype α] [DecidableEq α] (a : α) (q : FinDist α) :
    crossEntropy (dirac a) q = - Real.log (q.prob a) :=
  crossEntropy_dirac a q

/-- Claim 6 backing: the forced-log characterization, both directions. -/
example (F F' : ℝ → ℝ)
    (hF : ∀ x ∈ Set.Ioo (0:ℝ) 1, HasDerivAt F (F' x) x)
    (hmin : ChordMinAtTruth F)
    (hanti : StrictAntiOn F (Set.Ioo (0:ℝ) 1)) :
    ∃ a d : ℝ, 0 < a ∧ ∀ x ∈ Set.Ioo (0:ℝ) 1,
      F x = -a * Real.log x + d :=
  loss_forced_to_neg_log F F' hF hmin hanti

/-- Claim 6 backing, converse: the negative log HAS the property, so the
    characterization is exact. -/
example (a d : ℝ) (ha : 0 ≤ a) (F : ℝ → ℝ)
    (hFeq : ∀ x ∈ Set.Ioo (0:ℝ) 1, F x = -a * Real.log x + d) :
    ChordMinAtTruth F :=
  negLog_chordMinAtTruth a d ha F hFeq

/-- Claim 7 backing (the IDENTITY half — the ponder's answer): on any class
    of full-support students, cross-entropy to the teacher and KL from the
    teacher have the same minimizers. -/
example {α : Type} [Fintype α] (t : FinDist α) {S : Set (FinDist α)}
    (hS : ∀ s ∈ S, ∀ i, 0 < s.prob i) {s₀ : FinDist α} (hs₀ : s₀ ∈ S) :
    IsMinOn (fun s => crossEntropy t s) S s₀ ↔
      IsMinOn (fun s => klDivD t s) S s₀ :=
  crossEntropy_isMinOn_iff_klDivD t hS hs₀

/-- Claim 8 backing: KL is the wasted bits — the compact-form identity, its
    bits version, and the robot's exact 7/8. -/
example {α : Type} [Fintype α] (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    klDivD p q = crossEntropy p q - H p ∧
    klDivD p q / Real.log 2 = crossEntropyB p q - Hb p :=
  ⟨klDivD_eq_crossEntropy_sub_H p q hq, klDivD_div_log_two p q hq⟩

example : klDivD robotNew robotOld / Real.log 2 = 7 / 8 := robot_wasted_bits

/-! ### The nine Part-2 exhibits (one `rfl` per claim) -/

/-- **P2 Claim 1 — zipping recovers language trees → empirically
    correlated.** Benedetto, Caglioti & Loreto, *Language Trees and
    Zipping*, PRL 88, 048702 (2002): a gzip co-compression distance
    recovers language phylogeny and supports authorship attribution. The
    video presents it as an empirical estimate of cross-entropy and flags
    both caveats itself (not literally two distributions; gzip is far from
    the Shannon limit, 13:52–14:34). Published empirical result, external
    to this repository — evidence, not theorem. -/
theorem zippingRecoversLanguageTrees_exhibit :
    classifyCrossEntropyClaim .zippingRecoversLanguageTrees
      = .empiricallyCorrelated := rfl

/-- **P2 Claim 2 — cross-entropy is the mismatched-code cost → proven in
    house.** `crossEntropy_coding_theorem` (`SourceCoding.lean`, s735):
    the `q`-Shannon code is Kraft-admissible and its expected length on
    `p`-data is bracketed by `H_b(p,q) ≤ L < H_b(p,q) + 1` — the video's
    operational DEFINITION of cross-entropy, as a theorem. The robot walk
    is verified exactly: `robot_crossEntropyB = 21/8` (2.625 bits, video
    06:01). -/
theorem crossEntropyIsMismatchedCodeCost_exhibit :
    classifyCrossEntropyClaim .crossEntropyIsMismatchedCodeCost
      = .provenInHouse := rfl

/-- **P2 Claim 3 — cross-entropy is minimized at the truth → proven in
    house.** The V1.0 module recorded the converse as "classical, not
    formalized"; session 735 closed it: `klDivD_eq_zero_iff`
    (`CrossEntropyKL.lean`) proves `D_KL(p‖q) = 0 ↔ p = q` from the strict
    bound `log x < x - 1` (`x ≠ 1`), `gibbs_strict` makes every mismatch
    strictly overpay, and `crossEntropy_isLeast` packages the video's "one
    key point" (12:02–12:46): least value `H(p)`, attained at `q = p`. -/
theorem crossEntropyMinimizedAtTruth_exhibit :
    classifyCrossEntropyClaim .crossEntropyMinimizedAtTruth
      = .provenInHouse := rfl

/-- **P2 Claim 4 — cross-entropy is asymmetric → proven in house.** The
    video's 90/10 example involves `log 0.9`; the in-house witnesses use
    the dyadic `(1/4, 3/4)` so the kernel decides asymmetry by EXACT
    integer arithmetic: `crossEntropy_asymm_witness` reduces to `3 < 4`,
    `klDivD_asymm_witness` to `243 < 256` (i.e. `3⁵ < 2⁸`). Same
    phenomenon, exact arithmetic. -/
theorem crossEntropyIsAsymmetric_exhibit :
    classifyCrossEntropyClaim .crossEntropyIsAsymmetric
      = .provenInHouse := rfl

/-- **P2 Claim 5 — the pre-training loss is average surprisal → true
    identity, modeling claim.** The identity half is proved:
    `crossEntropy_dirac` (s735) shows cross-entropy against a one-hot
    target collapses to `-log q(true token)` — the video's "all of the
    zeros cancel" (21:17) — and `expected_loss_eq_crossEntropy`
    (`LossUniqueness.lean`) shows the per-context average of that loss IS
    an affine image of cross-entropy against the context's empirical
    distribution (23:49). "And this is what trains a language model" is a
    faithful description of ML practice, not a theorem about cognition —
    same verdict as V1.0's claim 5. -/
theorem pretrainingLossIsAvgSurprisal_exhibit :
    classifyCrossEntropyClaim .pretrainingLossIsAvgSurprisal
      = .trueIdentityModelingClaim := rfl

/-- **P2 Claim 6 — only the log makes truth optimal → proven in house.**
    The sequel's mathematical centerpiece, and the strongest new theorem of
    the session: `loss_forced_to_log` (`LossUniqueness.lean`) proves that a
    differentiable loss that is chord-minimal at the truth must be
    `c·log x + d` on `(0,1)`; `loss_forced_to_neg_log` adds strict decrease
    ("punish low probabilities") and pins `c < 0`; and
    `negLog_chordMinAtTruth` proves the CONVERSE, so the characterization
    is exact — the video's "your hand is forced … you actually have to use
    the negative log" (25:36–25:58), in both directions. -/
theorem onlyLogMakesTruthOptimal_exhibit :
    classifyCrossEntropyClaim .onlyLogMakesTruthOptimal
      = .provenInHouse := rfl

/-- **P2 Claim 7 — distillation softens the target → true identity,
    modeling claim.** The mathematical half is proved, and it answers the
    video's parting ponder (33:19 "what would happen if instead you used
    the KL divergence?"): `crossEntropy_isMinOn_iff_klDivD` — nothing
    changes; the objectives differ by the teacher's entropy, constant in
    the student. That distillation gives a "much richer" signal than
    one-hot pre-training (27:24) — the chess-coach analogy — is a modeling
    claim about learning dynamics, not proved here. -/
theorem distillationSoftensTheTarget_exhibit :
    classifyCrossEntropyClaim .distillationSoftensTheTarget
      = .trueIdentityModelingClaim := rfl

/-- **P2 Claim 8 — KL is the wasted bits → proven in house.** Ponder #1
    (32:58, "convince yourself that these two expressions really are the
    same") is `klDivD_eq_crossEntropy_sub_H`; the bits form
    `klDivD_div_log_two` reads it as wasted bits per symbol; the robot pays
    exactly `7/8` of a bit (`robot_wasted_bits`, video 32:17); and Gibbs
    (`klDivD_nonneg` + the s735 equality case) says the waste is zero only
    at a perfect model. -/
theorem klIsWastedBits_exhibit :
    classifyCrossEntropyClaim .klIsWastedBits = .provenInHouse := rfl

/-- **P2 Claim 9 — training LLMs is compression → stated correspondence.**
    TAUTOLOGY OF CONSTRUCTION, as with V1.0's `compressionIsIntelligence`:
    the classifier is DEFINED to say this. The video itself defers the
    substance — "one very visual and very beautiful compression algorithm
    … that you and I are going to dig into in the next part" (29:30) and
    the head-on assessment of the slogan (29:51) — to Part 3. The current
    rigorous shadow, cited not claimed: `crossEntropy_coding_theorem`
    (per-symbol: a model used as a code pays the cross-entropy) and
    `solomonoff_dominance` (V1.0). The sequence-level predictor→compressor
    equivalence via arithmetic coding is a named in-house build target for
    when Part 3 lands: `InformationTheory/ArithmeticCoding.lean`
    (interval-arithmetic coder + per-message `-log q + O(1)` bound,
    ~400–700 LOC). The three V1.0 permanent sorrys continue to carry the
    slogan's philosophical weight for the whole series; no new permanent
    admission is warranted by Part 2's content. -/
theorem trainingLLMsIsCompression_exhibit :
    classifyCrossEntropyClaim .trainingLLMsIsCompression
      = .statedCorrespondence := rfl

/-! ### Part-2 omnibus distribution -/

/-- All nine Part-2 claims, in lesson order. -/
def allCrossEntropyClaims : List CrossEntropyClaim :=
  [ .zippingRecoversLanguageTrees, .crossEntropyIsMismatchedCodeCost,
    .crossEntropyMinimizedAtTruth, .crossEntropyIsAsymmetric,
    .pretrainingLossIsAvgSurprisal, .onlyLogMakesTruthOptimal,
    .distillationSoftensTheTarget, .klIsWastedBits,
    .trainingLLMsIsCompression ]

/-- **The Part-2 register-sort distribution.**
    5 provenInHouse · 2 trueIdentityModelingClaim · 1 statedCorrespondence ·
    1 empiricallyCorrelated · 0 permanentGap. Part 2 is MORE provable than
    Part 1 (5/9 vs 4/8 genuine), and adds no new permanent gap — the V1.0
    admissions carry the series. -/
theorem part2_claims_audit :
    (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .provenInHouse)).length = 5 ∧
    (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .trueIdentityModelingClaim)).length = 2 ∧
    (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .statedCorrespondence)).length = 1 ∧
    (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .empiricallyCorrelated)).length = 1 ∧
    (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .permanentGap)).length = 0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- **The series-level audit (Parts 1 + 2, 17 claims).**
    9 provenInHouse · 3 trueIdentityModelingClaim · 2 statedCorrespondence ·
    2 empiricallyCorrelated · 1 permanentGap — with exactly three permanent
    honest-gap sorrys carrying the philosophy, unchanged from V1.0. -/
theorem series_claims_audit :
    (allEntropyClaims.filter
      (fun c => classifyEntropyClaim c == .provenInHouse)).length
    + (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .provenInHouse)).length = 9 ∧
    (allEntropyClaims.filter
      (fun c => classifyEntropyClaim c == .trueIdentityModelingClaim)).length
    + (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .trueIdentityModelingClaim)).length = 3 ∧
    (allEntropyClaims.filter
      (fun c => classifyEntropyClaim c == .statedCorrespondence)).length
    + (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .statedCorrespondence)).length = 2 ∧
    (allEntropyClaims.filter
      (fun c => classifyEntropyClaim c == .empiricallyCorrelated)).length
    + (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .empiricallyCorrelated)).length = 2 ∧
    (allEntropyClaims.filter
      (fun c => classifyEntropyClaim c == .permanentGap)).length
    + (allCrossEntropyClaims.filter
      (fun c => classifyCrossEntropyClaim c == .permanentGap)).length = 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyEntropyClaim)
#check (compression_claims_audit)
#check (classifyCrossEntropyClaim)
#check (part2_claims_audit)
#check (series_claims_audit)

/-- Regression: the classifier is total on all eight claims. -/
example : ∀ c : EntropyClaim, ∃ v : ClaimDisposition, classifyEntropyClaim c = v :=
  fun c => ⟨classifyEntropyClaim c, rfl⟩

/-- Regression: exactly four claims are NOT provenInHouse (the modeling claim, the
    correspondence, the empirical one, and the permanent gap). -/
example :
    (allEntropyClaims.filter (fun c => classifyEntropyClaim c != .provenInHouse)).length = 4 := by
  decide

/-- Regression: all eight claims are registered. -/
example : allEntropyClaims.length = 8 := rfl

/-- Regression: all nine Part-2 claims are registered (17 across the series). -/
example : allCrossEntropyClaims.length = 9 := rfl
example : allEntropyClaims.length + allCrossEntropyClaims.length = 17 := rfl

/-- Regression: the Part-2 classifier is total. -/
example : ∀ c : CrossEntropyClaim,
    ∃ v : ClaimDisposition, classifyCrossEntropyClaim c = v :=
  fun c => ⟨classifyCrossEntropyClaim c, rfl⟩

/-- Regression: the three permanent gaps are on record — Part 2 added NONE. -/
example : compressionPermanentGaps.length = 3 := rfl

-- If EntropyClaim gains a 9th constructor, `classifyEntropyClaim` will not
-- typecheck until a 9th arm is added — a deliberate regression fence.
-- Likewise CrossEntropyClaim: a 10th constructor (e.g. a Part-3 claim about
-- arithmetic coding) breaks `classifyCrossEntropyClaim` until sorted.

end PhysProof.Metatheory.Compression

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (applied ONLY to the substantive sorry-free declarations;
--  the three permanent sorrys are deliberately UNguarded)
namespace PhysProof.Metatheory.Compression
assert_no_sorry classifyEntropyClaim
assert_no_sorry compression_claims_audit
assert_no_sorry classifyCrossEntropyClaim
assert_no_sorry part2_claims_audit
assert_no_sorry series_claims_audit
assert_pure_kernel classifyEntropyClaim
assert_pure_kernel compression_claims_audit
assert_pure_kernel classifyCrossEntropyClaim
assert_pure_kernel part2_claims_audit
assert_pure_kernel series_claims_audit
end PhysProof.Metatheory.Compression
-- ============================================================
