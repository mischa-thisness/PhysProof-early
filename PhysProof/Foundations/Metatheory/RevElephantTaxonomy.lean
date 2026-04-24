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
ref: Mischa & Claude Opus 4.7, "The In-Verse Elephant, Compiled", paper/in-verse-elephant/ (2026-04-23), §5
url: https://physproof.thisness.us
links:
  - The In-Verse Elephant, Compiled (paper) | paper/in-verse-elephant/index.html | paper
  - Jaimungal, The Reverse Elephant (plenary) | https://www.youtube.com/watch?v=q2Zgp2EhSk8 | video
  - Session 247 honest-count framework | docs/WITNESS-DEPTH.md | doc
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-23
-/

import PhysProof.Foundations.Awareness.Core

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
| `.vacuous`           | Diagonalisation        | `honest_count_pipeline_live_axiom` (Awareness/PhysProof.lean) — Searle boundary |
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

- It does not touch the Searle-boundary axiom
  `honest_count_pipeline_live_axiom`. That axiom is Diagonalisation's
  canonical instance and is PERMANENT by design (retiring it would
  require encoding the Python detector pipeline's semantics into the
  Lean build itself).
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
    is the Searle-boundary axiom `honest_count_pipeline_live_axiom` in
    `Foundations/Awareness/PhysProof.lean`, which cannot be retired
    without encoding the Python detector pipeline's semantics into the
    Lean build itself. The axiom is self-referential: it asserts that
    the classifier-the-axiom-is-a-member-of is running.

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

/-- **§5 omnibus correspondence (paper's central technical thesis).**

    `classifyPhenomenon` is:
    - **surjective**: every Jaimungal phenomenon is exhibited by at
      least one proof-kind bucket;
    - **injective**: no two buckets collide in the same phenomenon;
    - **the Phantom-extended fifth row**: there exists a bucket
      mapping to `Phantom`, the phenomenon the paper adds.

    Conclusion: bucket ↔ phenomenon is a bijection
    `ProofKind ≃ Phenomenon`. Proof by exhibition (five `rfl`s
    packaged into one tuple). -/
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
