/- @dashboard
id: revelephant_taxonomy
label: RevElephant Taxonomy (§5 correspondence)
phase: 10
difficulty: easy
blocks: revelephant_bridge
blockedBy: awareness_core
desc: Five-to-four correspondence between the paper in-verse-elephant §5 phenomena (Anamorphosis / Blocked / Cornucopia / Diagonalisation / Phantom) and the session-247 honest-count buckets (genuine / specified / axiomDischarged / vacuous / unclassified). All proofs by rfl exhibition.
relevance: Paper §5's central technical thesis compiled into Lean. Every Jaimungal phenomenon is in bijection with one proof-kind bucket; the fifth (Phantom) is the row the paper adds in reply. Makes the correspondence kernel-checkable rather than prose-only.
diffRationale: Inductive + def + 5 rfl theorems + omnibus correspondence. Zero sorry. Zero axioms. Leaf module.
ref: Mischa & Claude Opus 4.7, "The In-Verse Elephant, Compiled", Papers/in-verse-elephant/ (2026-04-23), §5
url: https://physproof.thisness.us
links:
  - The In-Verse Elephant, Compiled (paper) | Papers/in-verse-elephant/index.html | paper
  - Jaimungal, The Reverse Elephant (plenary) | https://www.youtube.com/watch?v=q2Zgp2EhSk8 | video
  - Session 247 honest-count framework | docs/WITNESS-DEPTH.md | doc
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-23
-/

/- NARRATIVE
This module compiles the central thesis of the companion paper "The In-Verse Elephant, Compiled" into kernel-checkable Lean: it states that the five honest-count proof-kind buckets PhysProof uses to grade its own work line up one-for-one with the four phenomena Curt Jaimungal named in his Reverse Elephant plenary, plus a fifth (Phantom) the paper adds in reply. Concretely it defines an inductive Phenomenon (anamorphosis, blocked, cornucopia, diagonalisation, phantom) and a function classifyPhenomenon : ProofKind to Phenomenon mapping genuine to anamorphosis, specified to blocked, axiomDischarged to cornucopia, vacuous to diagonalisation, and unclassified to phantom. Five rfl theorems (anamorphosis_exhibit through phantom_exhibit) and the omnibus five_to_four_correspondence prove the map is surjective, injective, and Phantom-extended. The module is candid that this is a tautology of construction: classifyPhenomenon is defined to make the bijection hold, so the bijection carries no surprise; the genuine content lives in the exhibit docstrings, which cite concrete witnesses like spectral_gap_implies_exponential_decay, yang_mills_existence_and_mass_gap, the GUT embeddings, and the Searle boundary documented on the theorem honest_count_pipeline_live (formerly the axiom honest_count_pipeline_live_axiom, retired session 340; the extra-Lean engineering boundary is preserved in its docstring). The empirical touch is indirect, through those cited physics theorems rather than this scaffolding. As to status, I verified the file is genuinely sorry-free and axiom-free: every "sorry" occurrence sits inside a comment or docstring, no axiom declarations exist, and the only nontrivial proof closes honestly by case analysis.
-/

/- PLAIN
Imagine five everyday words for "the same thing seen wrong" — a stretched portrait, a hidden corner, an overflowing horn, a splitting mirror, and a ghost added in reply — and you build a labeling machine that pairs each one-to-one with its own bin, then prove the sorting always lands where you arranged it to. The catch, stated honestly, is that you designed the bins and the labels to match, so the proof is really a **tidy filing system** rather than a discovery — it shows the matching is consistent, not that the original story about the world was true.
confidence: 80
breaks: The bijection drawing cannot show that the real weight lives in the exhibit docstrings' cross-module citations, nor the precise 'tautology of construction' subtlety.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="15" cy="14" r="3.5" stroke="var(--green)"/>
  <circle cx="15" cy="28" r="3.5" stroke="var(--green)"/>
  <circle cx="15" cy="42" r="3.5" stroke="var(--green)"/>
  <circle cx="15" cy="56" r="3.5" stroke="var(--green)"/>
  <circle cx="15" cy="70" r="3.5" stroke="var(--amber)"/>
  <line x1="19" y1="14" x2="54" y2="14" stroke="var(--green)" stroke-width="2"/>
  <line x1="19" y1="28" x2="54" y2="28" stroke="var(--green)" stroke-width="2"/>
  <line x1="19" y1="42" x2="54" y2="42" stroke="var(--green)" stroke-width="2"/>
  <line x1="19" y1="56" x2="54" y2="56" stroke="var(--green)" stroke-width="2"/>
  <line x1="19" y1="70" x2="54" y2="70" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <rect x="54.5" y="10" width="13" height="8" rx="1" stroke="var(--text2)"/>
  <rect x="54.5" y="24" width="13" height="8" rx="1" stroke="var(--text2)"/>
  <rect x="54.5" y="38" width="13" height="8" rx="1" stroke="var(--text2)"/>
  <rect x="54.5" y="52" width="13" height="8" rx="1" stroke="var(--text2)"/>
  <rect x="54.5" y="66" width="13" height="8" rx="1" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Util.AssertPureKernel

/-!
# PhysProof.Foundations.Metatheory.RevElephantTaxonomy

Machine-checkable statement of the paper *The In-Verse Elephant,
Compiled* §5 correspondence theorem: the five proof-kind buckets of
the session-247 honest-count framework partition into a bijection with
Jaimungal 2026's four phenomena plus a fifth (Phantom) the paper adds.

## The correspondence

| Bucket (`ProofKind`) | Phenomenon             | Canonical exhibit |
|----------------------|------------------------|-------------------|
| `.genuine`           | Anamorphosis           | `spectral_gap_implies_exponential_decay` (Analysis/SpectralGap/CorrelationDecay.lean) |
| `.specified`         | Blocked                | `yang_mills_existence_and_mass_gap` + `_unconditional` (Targets/YangMillsMassGap.lean) |
| `.axiomDischarged`   | Cornucopia             | GUT embeddings: SU(5), Spin(10), Pati-Salam (Targets/GrandUnification.lean, Physics/GUT/*) |
| `.vacuous`           | Diagonalisation        | Searle boundary on `honest_count_pipeline_live` (Awareness/PhysProof.lean; former axiom, retired s340 to a stub-witness theorem) |
| `.unclassified`      | Phantom                | Session-270 scanner fix (commit d82afa12): 51 phantom edges, coverage 71.1%→33.6% |

## What this module does

- Defines `Phenomenon`, the 5-case inductive matching the paper's §5
  phenomenon list plus the in-reply Phantom row.
- Defines `classifyPhenomenon : ProofKind → Phenomenon`, the
  correspondence function.
- States five `rfl` exhibit theorems (one per row of the table).
- States and proves the omnibus `five_to_four_correspondence`
  (surjection + injection + Phantom witness).

## What this module does NOT do

- It does not claim that any *specific* theorem in PhysProof "is"
  an Anamorphosis in any richer sense than the bucket membership
  reported by the classifier. The bucket membership is what the
  classifier says; the phenomenon correspondence is defined to match.
  Jaimungal's risk-of-decoration bite is answered by (a) the sibling
  modules that cite concrete theorems for each row, (b) the
  cohomological reading in `SheafOfSorries.lean` (which is a
  *research direction*, not a theorem).

- It does not re-litigate the Searle boundary documented on
  `honest_count_pipeline_live` (Awareness/PhysProof.lean). The former
  `honest_count_pipeline_live_axiom` — Diagonalisation's canonical
  instance at paper time (April 2026) — was retired in session 340 to a
  stub-witness theorem via the careful-statement move. The boundary
  itself remains PERMANENT by design as an extra-Lean engineering
  invariant: encoding the Python detector pipeline's semantics into the
  Lean build is out of scope (see that theorem's "What was retired"
  docstring and docs/WITNESS-DEPTH.md).

## Reading guide — what "theorem" means here

**Every theorem in this module is a tautology of construction.** The
function `classifyPhenomenon : ProofKind → Phenomenon` is *defined* to
make the bijection hold; the five `*_exhibit` proofs reduce to `rfl`
because each equation unfolds its left-hand side one step. The omnibus
`five_to_four_correspondence` is a tuple of those `rfl`s plus a
case-split on `ProofKind`.

The load-bearing content is **not** the bijection itself (nothing else
could happen once the function is defined that way) but the *exhibit
citations* in each `*_exhibit` theorem's docstring. Those citations
point at concrete PhysProof declarations — `spectral_gap_implies_exponential_decay`,
`yang_mills_existence_and_mass_gap`, the GUT embeddings,
the Searle boundary on `honest_count_pipeline_live` (former axiom,
retired s340), the session-270 scanner fix — and
the paper's §5 claim only cashes out insofar as each of those
exhibit targets is itself a real witness of its bucket.

The paper's §5 "Proof: by exhibition of canonical examples" phrasing is
honest by the same standard: what is proved by exhibition is that
each bucket is non-empty and each phenomenon has at least one
canonical instance. A sophomore reader who stops at the Lean
`theorem` keyword would over-read the content. Read the exhibit
docstrings, then decide how weighty the correspondence is.
-/

namespace PhysProof.Metatheory.RevElephant

open PhysProof.Awareness

/-- The five phenomena of the in-verse-elephant correspondence.

    Four are named in Jaimungal 2026 plenary (Anamorphosis / Blocked /
    Cornucopia / Diagonalisation); the fifth (Phantom) is added in
    reply by PhysProof to name the session-270 benchmark-coverage
    regression (71.1% → 33.6%) — an apparent global section that
    dissolves under scrutiny.

    Paper §5, Theorem: the bucket ↔ phenomenon map below is a bijection. -/
inductive Phenomenon
  /-- A: local patches glue to a unique global, non-trivially
      (Earth → R² locally but S² globally). -/
  | anamorphosis
  /-- B: pairwise overlaps agree but no global section exists
      (sheaf cohomology, anomalies, Gribov, contextuality). -/
  | blocked
  /-- C: multiple incompatible global extensions
      (Norton's dome, GR, GUT embedding choice). -/
  | cornucopia
  /-- D: Gödelian self-reference
      (Gödel, Löb, Turing halting, Lawvere fixed point). -/
  | diagonalisation
  /-- E: apparent global section that dissolves under scrutiny
      (session-270 scanner regression — added in reply to Jaimungal). -/
  | phantom
  deriving DecidableEq, Inhabited, Repr

/-- The §5 correspondence function. Each proof-kind bucket is dual (in
    the paper's five-to-four sense, with Phantom as the added fifth) to
    exactly one Jaimungal phenomenon.

    Design note on `unclassified → phantom`. The classifier's
    `.unclassified` fibre is the fall-through for declarations whose
    proof body matches none of the four syntactic detectors. The
    paper's "silent findings" column of `.proof-kind-summary.json`
    counts a related but not identical set: declarations that a
    detector *did* flag but which are not tracked in `.sorry-db`. The
    two coincide at the project's current state (silent count is 0
    since session 273), which is why the bijection below is clean. If
    they diverge in a future refactor, this comment should be revised
    along with the `rfl` proof of `phantom_exhibit`. -/
def classifyPhenomenon : ProofKind → Phenomenon
  | .genuine         => .anamorphosis
  | .specified       => .blocked
  | .axiomDischarged => .cornucopia
  | .vacuous         => .diagonalisation
  | .unclassified    => .phantom

/-- **§5 exhibit A — Anamorphosis.** The canonical PhysProof exhibit
    is `spectral_gap_implies_exponential_decay` in
    `Analysis/SpectralGap/CorrelationDecay.lean`: local pointwise
    data (mass gap, ground state, spatial separation) glues to a
    unique global exponential-decay bound via non-trivial spectral
    machinery (excited-subspace decomposition + Cauchy–Schwarz +
    Lieb–Robinson). Sorry-free; genuinely non-pointwise. -/
theorem anamorphosis_exhibit :
    classifyPhenomenon ProofKind.genuine = Phenomenon.anamorphosis := rfl

/-- **§5 exhibit B — Blocked.** The canonical PhysProof exhibit is
    `yang_mills_existence_and_mass_gap` (conditional form, bucket
    `.specified`) paired with the honest
    `yang_mills_existence_and_mass_gap_unconditional` companion
    (currently sorry-carrying — the Clay Millennium Problem). For
    Awareness, the Blocked-analogue manifests as witness-depth rather
    than a stuck companion; see `AwarenessRevElephantBridge.lean`. -/
theorem blocked_exhibit :
    classifyPhenomenon ProofKind.specified = Phenomenon.blocked := rfl

/-- **§5 exhibit C — Cornucopia.** The canonical PhysProof exhibit is
    the GUT embedding choice: SU(5) (Physics/GUT/GeorgiGlashow.lean),
    Spin(10) (Physics/GUT/Spin10Model.lean), and Pati-Salam each
    supply a valid local-to-global extension; no canonical gluing
    selects among them without a physics-standard axiom specifying
    which breaking pattern nature realises. Each capstone is
    axiom-discharged against its respective GUT-specific axiom in
    `Targets/GrandUnification.lean`. -/
theorem cornucopia_exhibit :
    classifyPhenomenon ProofKind.axiomDischarged = Phenomenon.cornucopia := rfl

/-- **§5 exhibit D — Diagonalisation.** The canonical PhysProof exhibit
    WAS the Searle-boundary axiom `honest_count_pipeline_live_axiom` in
    `Foundations/Awareness/PhysProof.lean` (paper V1, April 2026).
    Session 340 retired it to the stub-witness theorem
    `honest_count_pipeline_live`; the Searle boundary itself — that the
    live Python detector pipeline's semantics cannot be encoded into the
    Lean build — survives as the declared stub-vs-operating-artefact
    witness gap documented in that theorem's docstring. The
    self-referential shape is unchanged: the engineering invariant
    asserts that the classifier-the-declaration-is-graded-by is running.

    Note: the `.vacuous` bucket also covers exfalso-from-False and
    True-conclusion patterns; those are not Diagonalisation per se but
    are listed together with the Searle boundary in the paper's §5
    table (`V / Searle boundary`). -/
theorem diagonalisation_exhibit :
    classifyPhenomenon ProofKind.vacuous = Phenomenon.diagonalisation := rfl

/-- **§5 exhibit E — Phantom.** The canonical PhysProof exhibit is the
    session-270 scanner fix (commit `d82afa12`): 51 phantom edges
    were eliminated from the axiom-experiment coverage matrix,
    dropping the reported coverage from 71.1% to 33.6%. The prior
    71.1% was an apparent global section that dissolved under
    scrutiny.

    `.unclassified` covers the classifier's fall-through fibre, which
    at the current project state contains the Phantom-adjacent cases
    (silent findings absent from `.sorry-db`). See the docstring on
    `classifyPhenomenon` for the semantic-vs-formal distinction. -/
theorem phantom_exhibit :
    classifyPhenomenon ProofKind.unclassified = Phenomenon.phantom := rfl

/-- **§5 omnibus correspondence — tautology of construction.**

    **Status.** This is a theorem in the Lean sense (a typechecked
    `Prop`) and a *tautology of construction* in the mathematical
    sense: `classifyPhenomenon` was defined above to map
    `.genuine ↦ .anamorphosis`, `.specified ↦ .blocked`, etc., and
    the statement below is the bijectionhood of that exact
    definition. Proof is five `rfl`s for surjection, a 5 × 5
    case-split for injection, and a direct witness for the Phantom
    row. Nothing else could happen once `classifyPhenomenon` is
    given one constructor per bucket.

    **What this does compile.** The paper's §5 thesis — that there
    is a five-to-four correspondence (four Jaimungal phenomena plus
    an in-reply Phantom) — becomes kernel-checkable here in the
    specific sense that *the bucket labels and the phenomenon labels
    agree*. The thesis's scientific content lives in the five
    `*_exhibit` docstrings above, which cite concrete PhysProof
    declarations (one per bucket). The content that a sophomore
    should read for weight is those citations, not this omnibus.

    **Stated content:** `classifyPhenomenon` is:
    - **surjective**: every Jaimungal phenomenon is exhibited by at
      least one proof-kind bucket;
    - **injective**: no two buckets collide in the same phenomenon;
    - **Phantom-extended**: there exists a bucket mapping to
      `Phantom`, the phenomenon the paper adds.

    Equivalently: bucket ↔ phenomenon is a bijection
    `ProofKind ≃ Phenomenon` induced by the case-by-case definition
    above. Paper §5: "Proof: by exhibition of canonical examples."
    This Lean proof is that same exhibition, one row at a time. -/
theorem five_to_four_correspondence :
    Function.Surjective classifyPhenomenon ∧
    Function.Injective classifyPhenomenon ∧
    ∃ k : ProofKind, classifyPhenomenon k = Phenomenon.phantom := by
  refine ⟨?_, ?_, ⟨ProofKind.unclassified, rfl⟩⟩
  · -- surjection
    intro p
    cases p
    · exact ⟨ProofKind.genuine, rfl⟩
    · exact ⟨ProofKind.specified, rfl⟩
    · exact ⟨ProofKind.axiomDischarged, rfl⟩
    · exact ⟨ProofKind.vacuous, rfl⟩
    · exact ⟨ProofKind.unclassified, rfl⟩
  · -- injection: 5 x 5 = 25 cases; 5 close by rfl, 20 by
    -- constructor-injection contradiction
    intro k1 k2 h
    cases k1 <;> cases k2 <;>
      first | rfl | (simp [classifyPhenomenon] at h)

/-- Regression footer: ensure the five exhibit theorems and the
    omnibus all typecheck and the classifier is total on the five
    constructors. -/
example : ∀ k : ProofKind, ∃ p : Phenomenon, classifyPhenomenon k = p := by
  intro k; exact ⟨classifyPhenomenon k, rfl⟩

-- #check ProofKind  -- 5 constructors
-- If ProofKind ever gains a 6th constructor, `classifyPhenomenon`
-- (above) will not typecheck until a 6th `Phenomenon` case is added
-- — a deliberate regression fence. See docs/WITNESS-DEPTH.md for
-- the case for/against adding a sixth bucket.

end PhysProof.Metatheory.RevElephant

-- ============================================================
-- Pure-kernel guards (session 787).
-- A `collectAxioms` census over the 19 headline anchors measured every
-- theorem in this module as resting on nothing but propext,
-- Classical.choice and Quot.sound. These guards turn that measurement
-- into a build invariant: if a future edit routes any of these through a
-- project axiom, a `sorry`, or a `native_decide` (which discharges via the
-- compiled evaluator and adds a generated axiom), the BUILD fails rather
-- than the docstring quietly going stale. See docs/AXIOM-LEDGER.md.
namespace PhysProof.Metatheory.RevElephant
assert_pure_kernel anamorphosis_exhibit
assert_pure_kernel blocked_exhibit
assert_pure_kernel cornucopia_exhibit
assert_pure_kernel diagonalisation_exhibit
assert_pure_kernel phantom_exhibit
assert_pure_kernel five_to_four_correspondence
end PhysProof.Metatheory.RevElephant
-- ============================================================
