/- @dashboard
id: compression_intelligence
label: Compression Is Intelligence (entropy thesis audit)
phase: 10
difficulty: medium
blocks:
blockedBy: shannon_entropy, cross_entropy_kl, source_coding, kolmogorov_complexity, algorithmic_probability
witness_level: intended
domain: information_theory
desc: 3Blue1Brown's "Reinventing Entropy | Compression & Intelligence" compiled into a machine-checkable register-sort of eight claims into five dispositions. Four classical claims (entropy = expected surprisal, source-coding limit, Kraft–McMillan, cross-entropy ≥ entropy) are provenInHouse, citing the new InformationTheory/ theorems; the LLM-loss identity is a true-identity-with-modeling-claim; "compression is intelligence" is a statedCorrespondence (tautology of construction); scaling-to-the-entropy-floor is empiricallyCorrelated (Delétang 2023, Huang 2024); the optimal-compressor ideal is a permanentGap citing K_not_computable. Three permanent honest-gap sorrys (compression≠understanding, optimal-compressor-unrealizable, loss-minimization⇏agency).
relevance: Threads "compression is intelligence" into the It-from-Bit / algorithmic-probability arc. UNLIKE the Chiang reply (mostly concessions), this companion is high-proven-content: four of the video's load-bearing claims become genuine in-house theorems. The philosophical slogan is honestly sorted as correspondence-plus-gaps; the most honest part of the module is its three permanent sorrys, not its green theorems.
diffRationale: Inductive EntropyClaim (8) + ClaimDisposition (5) + classifier + 8 rfl-exhibits citing genuine theorems + omnibus distribution (by decide) + 3 permanent honest-gap sorrys. Zero axioms; three permanent sorrys by design.
ref: Shannon, Bell Syst. Tech. J. 27 (1948); Kraft (1949); McMillan (1956); Solomonoff (1964); Hutter, Universal AI (2005); Delétang et al. (2023); Huang et al. (2024); 3Blue1Brown, "Reinventing Entropy" (2026)
url: https://physproof.thisness.us/compression-intelligence
links:
  - Compression Is Intelligence, Compiled (paper) | https://physproof.thisness.us/compression-intelligence | paper
  - 3Blue1Brown, Reinventing Entropy (video) | https://www.youtube.com/watch?v=l6DKRf-fAAM | video
  - Algorithmic Probability (Solomonoff prior) | https://physproof.thisness.us/ | node
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-08
-/

/- NARRATIVE
This module compiles 3Blue1Brown's "Reinventing Entropy | Compression &
Intelligence" (Part 1) into a machine-checkable register-sort of the video's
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
Imagine sorting a famous YouTuber's eight bold statements into five labeled trays — "we proved this," "the math is real but the story around it isn't," "this is just a name we gave it," "the data agrees but it's not proven," and "honestly, still an open question." This file does exactly that for the claim that **compression is intelligence**: four hard math facts about squeezing information down to its smallest size land in the green proved tray, while three statements (that good compression means real understanding, that a perfect compressor is buildable, and that minimizing error makes something an agent) are deliberately parked in the red open-question tray rather than faking an answer.
confidence: 84
breaks: the colored trays look like neutral filing, but they hide that the green tray holds genuine theorems while the red tray's gaps are deliberate permanent admissions (not pending work) and the slogan-tray is true only because the sorter was defined that way.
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
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity
import PhysProof.Foundations.AlgorithmicInfo.AlgorithmicProbability
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.CompressionIntelligence

3Blue1Brown's *Reinventing Entropy | Compression & Intelligence* (Part 1)
compiled into a machine-checkable register-sort. The companion prose paper is
*Compression Is Intelligence, Compiled* (`Papers/compression-intelligence/`).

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

Typed `sorry`, not `axiom`, so they stay visible in `.sorry-db` and land in the
`stuck` bucket. Tagged `compression-intelligence` / `permanent-by-design` /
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

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyEntropyClaim)
#check (compression_claims_audit)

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

/-- Regression: the three permanent gaps are on record. -/
example : compressionPermanentGaps.length = 3 := rfl

-- If EntropyClaim gains a 9th constructor, `classifyEntropyClaim` will not
-- typecheck until a 9th arm is added — a deliberate regression fence.

end PhysProof.Metatheory.Compression

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (applied ONLY to the substantive sorry-free declarations;
--  the three permanent sorrys are deliberately UNguarded)
namespace PhysProof.Metatheory.Compression
assert_no_sorry classifyEntropyClaim
assert_no_sorry compression_claims_audit
assert_pure_kernel classifyEntropyClaim
assert_pure_kernel compression_claims_audit
end PhysProof.Metatheory.Compression
-- ============================================================
