/- @dashboard
id: sheaf_of_sorries
label: Sheaf of Sorries (§5-§6 research direction)
phase: 11
difficulty: millennium
blocks:
blockedBy: awareness_core, revelephant_taxonomy
desc: Paper in-verse-elephant §5-§6 skeleton for the "sheaf of sorries" — the module-level dependency graph as Alexandrov site, the proof-kind classifier as presheaf, H^0/H^1/H^2 corresponding to global sections / Blocked obstructions / Cornucopia. Research direction; three axioms state the cohomological propositions without attempting to discharge them.
relevance: Paper §6 closing paragraph explicitly frames these as research directions, not theorems. This module lands the framing in Lean (axioms are honest; sorry in a theorem body would be misleading). Full discharge would require Mathlib's SheafCohomology + a module-level import graph JSON — deferred.
diffRationale: ModuleDAG structure + 3 research-direction axioms + 2 paper-§6 falsifier axioms + Agenda record. Five new axioms at physics-extended level, all with retirement paths in docstrings pointing at full Tier 4. The five s468 sorry companions were re-marked UNDISCHARGEABLE-AS-TYPED in s647 (opaque axiom-schema heads; retained as honest markers, not open work).
ref: Mischa & Claude Opus 4.7, "The In-Verse Elephant, Compiled", Papers/in-verse-elephant/ (2026-04-23), §5-§6 and Appendix B
url: https://physproof.thisness.us
links:
  - The In-Verse Elephant, Compiled (paper) §6 | Papers/in-verse-elephant/index.html#sec6 | paper
  - Appendix B — The sheaf of sorries, in summary | Papers/in-verse-elephant/index.html#appB | paper
  - Abramsky & Brandenburger (2011) arXiv:1101.2026 | https://arxiv.org/abs/1101.2026 | paper
  - Mathlib Alexandrov topology | Topology.Order.UpperLowerSetTopology | code
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-23
-/

/- NARRATIVE
This module asks a strange and beautiful question: if you treat a proof library's own honesty record as a geometric object, what is its "shape"? It compiles sections 5-6 of the companion paper The In-Verse Elephant, Compiled, which reads the module-level import graph as an Alexandrov site, the proof-kind classifier as a presheaf over it, and the cohomology groups H0, H1, H2 as global sections, Blocked obstructions, and Cornucopia (incompatible gluings) respectively. The Lean scaffolding lands concretely: Module, the ModuleDAG structure (vertices, import edges, direct acyclicity), the ImportLE preorder via Relation.ReflTransGen, the ClassifierRestriction abbreviation, and the SheafOfSorriesAgenda record collecting the claims for future promotion. The three cohomological propositions and two scientific falsifiers (specified-bucket nonempty should force nontrivial H1; axiomDischarged nonempty should force nontrivial H2) are stated as five axioms, deliberately the honest idiom for "declared, not discharged" — the paper's section 6 explicitly frames all of this as a research direction, not theorems. There is no experimental physics here; it is self-referential meta-mathematics over the project's own corpus, with the GUT embedding choice (SU(5)/Spin(10)/Pati-Salam) named as the canonical H2 obstruction. Formalization status: this file carries five axiom declarations and five real proof-term sorrys, the latter all in the *_unconditional companions (H0/H1/H2 plus the two falsifiers) added in session 468 per the witness-depth convention. A session-647 audit corrected the companions' status: each concludes Nonempty of an opaque axiom-schema, so they are undischargeable as typed — no AlexandrovSheaf/CechSetCohomology build can inhabit an uninterpreted constant without a new axiom (the s579 AVOID pattern) — and the two falsifier companions' universal claims additionally contradict the falsifiers' own deliberately-able-to-fail design. The companions are retained as honest markers (they are referenced across session records); the real promotion path is to replace the axiom-schemas with definitional Props, then restate or delete the companions. The skeleton compiles and is kernel-checkable; the cohomological content remains, by design, conjectural and open.
-/

/- PLAIN
Imagine a library where every book is stamped **fully verified**, **verified but leaning on an assumption**, or **unfinished**, and you ask whether those stamps fit together consistently across the whole building — or whether some shelves quietly disagree with their neighbors. This file sets up the bookkeeping skeleton for measuring exactly that kind of seam, but it carefully writes the questions down as open conjectures rather than pretending to have answered them.
confidence: 58
breaks: The shelf of stamped books shows label-consistency but not the actual engine — sheaf/Cech cohomology over the module-import graph — that turns 'seams between shelves' into precise H0/H1/H2.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="16" width="34" height="12" rx="1.5" stroke="var(--text2)"/>
  <rect x="10" y="32" width="34" height="12" rx="1.5" stroke="var(--text2)"/>
  <rect x="10" y="48" width="34" height="12" rx="1.5" stroke="var(--text2)"/>
  <polyline points="33,22 36,25 41,19" stroke="var(--green)" stroke-width="2"/>
  <line x1="34" y1="38" x2="41" y2="38" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="37" cy="54" r="2.4" stroke="var(--red)"/>
  <path d="M46 17 Q50 17 50 26 Q50 37 53 38 Q50 39 50 50 Q50 59 46 59" stroke="var(--text2)"/>
  <path d="M59 28 Q59 21 65 21 Q71 21 71 28 Q71 33 66 34 L66 38" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="66" cy="43" r="1.8" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Metatheory.RevElephantTaxonomy

/-!
# PhysProof.Foundations.Metatheory.SheafOfSorries

**Research direction, not theorem.** Paper *The In-Verse Elephant,
Compiled* §6 closing paragraph:

> "We emphasise: these are *research directions*, not proved theorems.
> The sheaf of sorries is a real object in the sense that the
> classifier exists, the presheaf structure is well-defined, and the
> dependency graph is available as a JSON file served at
> `/api/intelligence`. The cohomological content is conjectural."

This module lands that framing in Lean in the weakest form that still
compiles and is kernel-checkable. The three §6 propositions and the
two §6 falsifiers are stated as **axioms** — one honest Lean idiom for
"these are propositions whose truth-status we are declaring without
attempting to discharge." Axioms flow through
`scripts/axiom-stratification.py` and land at level 4
(Physics-Extended) with retirement paths named in each docstring.

## Why skeleton, not full Tier 4

Full Tier 4 would import `Mathlib.CategoryTheory.Sites.SheafCohomology`,
define the Alexandrov topology instance on the module DAG, and state
the three propositions as theorems-with-sorry-bodies using Mathlib's
`Sheaf.H` derived sheaf cohomology (via Ext). That path is ~5
session-blocks of work and risks Mathlib-drift fragility. The
skeleton here (a) lands the paper's promise that a Lean module
exists, (b) does not pretend the math is done, (c) avoids a
build-time cost regression, and (d) leaves a clean seam for a future
session to promote the axioms to theorems.

## What lands

- `Module : Type := String` — Lean modules as string names for this
  abstract development.
- `ModuleDAG` structure — vertices, edges, acyclicity.
- `ImportLE` — preorder on modules induced by reverse-reachability.
- Three research-direction axioms (H⁰, Ĥ¹, Ĥ²) stated as predicates
  on a `ModuleDAG` and its classifier-restriction.
- Two paper-§6 falsifier axioms naming the explicit scientific
  falsifiers the paper enumerates.
- `SheafOfSorriesAgenda` record collecting the pieces for future
  promotion.

## Paper's two scientific falsifiers (§6 closing paragraph)

1. "If Ĥ¹ is empty but specified is non-empty, the correspondence fails."
2. "If Ĥ² is empty but GUT-style Cornucopia persists, the correspondence fails."

Both are stated below as axioms. Their purpose is to pin the paper's
honest disclaimer into the source — the correspondence is supposed to
FAIL under these two conditions, and the framework should know it.
-/

namespace PhysProof.Metatheory.SheafOfSorries

open PhysProof.Awareness

/-- A Lean module, identified by its fully-qualified string name
    (e.g. `"PhysProof.Foundations.Awareness.Core"`). A richer
    `ModuleName` type is available in `Lean.Elab.Import`; the abstract
    development here does not depend on anything more than the
    preorder of modules by import-reachability. -/
def Module : Type := String

instance : DecidableEq Module := inferInstanceAs (DecidableEq String)

/-- The module-level dependency graph of a Lean 4 project. Vertices
    are Lean modules; `imports a b` means `a` directly imports `b`.

    The `acyclic` field enforces direct (non-self) acyclicity.
    Transitive acyclicity is guaranteed by Lean's build system — no
    Lean project can have a cyclic import chain without the build
    failing — so the preorder `ImportLE` below is well-defined. -/
structure ModuleDAG where
  /-- Module vertices. -/
  modules : List Module
  /-- Direct-import edge relation. -/
  imports : Module → Module → Prop
  /-- Direct acyclicity (no self-imports). -/
  acyclic : ∀ m : Module, ¬ imports m m

/-- The preorder on modules induced by reverse import-reachability:
    `m₁ ≤ m₂` iff `m₂` transitively imports `m₁`. In this preorder,
    "smaller" modules are dependencies of "larger" ones. -/
def ImportLE (G : ModuleDAG) (m₁ m₂ : Module) : Prop :=
  Relation.ReflTransGen G.imports m₂ m₁

/-- A classifier-restriction: a function assigning each module a list
    of (declaration name, proof kind) pairs. In the live project this
    is extracted by `scripts/classify-proof-kind.py` from `.sorry-db`
    and `.proof-kind-summary.json`. -/
abbrev ClassifierRestriction := Module → List (String × ProofKind)

-- ─────────────────────────────────────────────────────────────────
-- Research-direction axioms (paper §6 propositions 6.1, 6.2, 6.3)
-- ─────────────────────────────────────────────────────────────────

/-- **Paper §6 Proposition 6.1 — H⁰ = global sections.** RESEARCH DIRECTION.

    The global sections of the proof-kind presheaf on the Alexandrov
    site of the module DAG are exactly the classifier-restrictions
    that agree on overlaps — equivalently, bucket decisions that do
    not depend on which sub-DAG we restrict to.

    Paper §6: "Session 270's scanner fix (51 phantom edges) was the
    observation that a prior `H⁰` was not a genuine global section:
    on some overlaps, the assignment disagreed with itself."

    **Retirement path.** Full Tier 4 promotes this to a theorem using
    `Mathlib.Topology.Sheaves.Alexandrov.principalsKanExtension` + the
    sheafification criterion on Alexandrov sites on preorders. Blocked
    on Mathlib v4.30 stability for the new Alexandrov-sheaf module. -/
axiom H0_global_sections_axiom
    (G : ModuleDAG) (classify : ClassifierRestriction) : Prop

/-- **UNCONDITIONAL H0_global_sections_axiom — UNDISCHARGEABLE AS TYPED
    (status corrected s647; was "OPEN").**

    This s468 companion states `Nonempty (H0_global_sections_axiom G
    classify)` for every DAG and every classifier. But
    `H0_global_sections_axiom` is an *opaque axiom-schema* — an
    uninterpreted `Prop`-valued constant with no definition — so no
    amount of in-house cohomology building can inhabit it: the
    Alexandrov-sheaf build this docstring used to promise
    (`PhysProof/CategoryTheory/AlexandrovSheaf.lean`, ~800 LOC) would
    produce theorems about *defined* presheaves, never an inhabitant of
    an uninterpreted constant. Discharging this sorry as typed would
    require introducing a new axiom — exactly the fake-intent pattern
    the s579 hardening dossier (`META/hardening-dossier-s579.md`) marks
    AVOID.

    The honest "stated, not attempted" content of this module is the
    axiom alone (see the module header). The companion is retained
    because it is referenced across session records; its sorry stands
    as an explicit marker that the s468 witness-depth lift mis-fired on
    opaque axiom-schemas. The real promotion path is to REPLACE the
    axiom-schema with a definitional `Prop` (full Tier 4), then restate
    this companion against the definitional form or delete it — not to
    inhabit the opaque constant. -/
theorem H0_global_sections_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    Nonempty (H0_global_sections_axiom G classify) := by
  sorry
  -- NOTE: s647 honesty correction — UNDISCHARGEABLE AS TYPED: the
  -- conclusion is `Nonempty` of an opaque axiom-schema, which no build
  -- can inhabit without a new axiom (s579 AVOID pattern). Retained as a
  -- marker (referenced in session records); resolve by replacing the
  -- axiom-schema with a definitional Prop, then restate or delete this.

/-- **Paper §6 Proposition 6.2 — Ĥ¹ = Blocked obstructions.**
    RESEARCH DIRECTION.

    The first Čech cohomology of the proof-kind presheaf is the space
    of obstructions-to-global-proofhood: non-trivial elements are
    precisely the `.specified`-form theorems whose `*_unconditional`
    companions carry `sorry`. Corresponds to Jaimungal's phenomenon B
    (Blocked).

    **Retirement path.** Full Tier 4 promotes this to a theorem over
    Mathlib's Čech cochain complex functor applied to the
    proof-kind presheaf, with Ĥ¹ stated at the set-level (not as an
    abelian-category derived functor, since `ProofKind` is not a
    group). Blocked on Mathlib's set-level Čech cohomology reaching
    parity with the abelian version. The module-import JSON export
    landed session 308 (see `scripts/export-module-import-graph.py`
    → `.module-import-graph.json` → `intelligence.module_graph`). -/
axiom H1_cech_blocked_axiom
    (G : ModuleDAG) (classify : ClassifierRestriction) : Prop

/-- **UNCONDITIONAL H1_cech_blocked_axiom — UNDISCHARGEABLE AS TYPED
    (status corrected s647; was "OPEN").**

    This s468 companion states `Nonempty (H1_cech_blocked_axiom G
    classify)` for every DAG and every classifier. As with the H⁰
    companion above, `H1_cech_blocked_axiom` is an opaque axiom-schema
    with no definition, so the Čech set-cohomology build this docstring
    used to promise (`PhysProof/CategoryTheory/CechSetCohomology.lean`,
    ~1200 LOC) cannot inhabit it; discharge as typed would require a new
    axiom (the s579 AVOID pattern). Retained as a marker (referenced in
    session records); the real promotion path is to replace the
    axiom-schema with a definitional `Prop`, then restate or delete this
    companion. See `H0_global_sections_unconditional` for the full
    rationale. -/
theorem H1_cech_blocked_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    Nonempty (H1_cech_blocked_axiom G classify) := by
  sorry
  -- NOTE: s647 honesty correction — UNDISCHARGEABLE AS TYPED (opaque
  -- axiom-schema head; see the NOTE on H0_global_sections_unconditional).

/-- **Paper §6 Proposition 6.3 — Ĥ² = Cornucopia / incompatible gluings.**
    RESEARCH DIRECTION.

    The second Čech cohomology of the proof-kind presheaf carries the
    Cornucopia obstructions — non-trivial elements are triples of
    pairwise-compatible axiom-discharged capstones whose total gluing
    is incompatible. The canonical concrete instance is the GUT
    embedding choice (SU(5), Spin(10), Pati-Salam).

    **Retirement path.** Full Tier 4 promotes this to a theorem;
    same blockers as Proposition 6.2. -/
axiom H2_cech_cornucopia_axiom
    (G : ModuleDAG) (classify : ClassifierRestriction) : Prop

/-- **UNCONDITIONAL H2_cech_cornucopia_axiom — UNDISCHARGEABLE AS TYPED
    (status corrected s647; was "OPEN").**

    This s468 companion states `Nonempty (H2_cech_cornucopia_axiom G
    classify)` for every DAG and every classifier. As with the H⁰ and Ĥ¹
    companions above, `H2_cech_cornucopia_axiom` is an opaque
    axiom-schema with no definition, so neither the Čech set-cohomology
    build nor the GUT-embedding-incompatibility witness construction
    this docstring used to promise can inhabit it; discharge as typed
    would require a new axiom (the s579 AVOID pattern). Retained as a
    marker (referenced in session records); the real promotion path is
    to replace the axiom-schema with a definitional `Prop`, then restate
    or delete this companion. See `H0_global_sections_unconditional` for
    the full rationale. -/
theorem H2_cech_cornucopia_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    Nonempty (H2_cech_cornucopia_axiom G classify) := by
  sorry
  -- NOTE: s647 honesty correction — UNDISCHARGEABLE AS TYPED (opaque
  -- axiom-schema head; see the NOTE on H0_global_sections_unconditional).

-- ─────────────────────────────────────────────────────────────────
-- Paper §6 falsifiers — the correspondence's explicit
-- failure conditions
-- ─────────────────────────────────────────────────────────────────

/-- **Paper §6 falsifier 1.** If the correspondence holds, a non-empty
    `.specified` bucket (there exist specified theorems in the repo)
    should produce a non-trivial Ĥ¹. The paper: "If Ĥ¹ is empty but
    specified is non-empty, the correspondence fails."

    This axiom states the direction the paper commits to; it is
    deliberately NOT proved. Proving it would falsify the paper's
    §6 honest disclaimer. -/
axiom correspondence_falsifier_specified_to_H1
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_specified_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.specified) : Prop

/-- **UNCONDITIONAL correspondence_falsifier_specified_to_H1 —
    UNDISCHARGEABLE AS TYPED, AND IN TENSION WITH THE FALSIFIER DESIGN
    (status corrected s647; was "OPEN").**

    Two distinct problems, both stated plainly:

    1. As with the H⁰/Ĥ¹/Ĥ² companions above, the conclusion is
       `Nonempty` of an opaque axiom-schema, which no cohomology build
       can inhabit; discharge as typed would require a new axiom (the
       s579 AVOID pattern).
    2. The universal claim contradicts the falsifier's own design: the
       original axiom's docstring says the falsifier direction is
       "deliberately NOT proved" because the correspondence is supposed
       to be able to FAIL under its hypothesis. A companion asserting
       the falsifier proposition holds in EVERY instance would, if it
       were ever discharged, undercut the paper's §6 honest disclaimer
       rather than fulfil it.

    Retained as a marker (referenced in session records); the real
    resolution is to replace the axiom-schema with a definitional
    `Prop` whose falsifiability is visible in its statement, then
    restate or delete this companion. See
    `H0_global_sections_unconditional` for the full rationale. -/
theorem correspondence_falsifier_specified_to_H1_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_specified_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.specified) :
    Nonempty (correspondence_falsifier_specified_to_H1
      G classify h_specified_nonempty) := by
  sorry
  -- NOTE: s647 honesty correction — UNDISCHARGEABLE AS TYPED (opaque
  -- axiom-schema head) and in tension with the falsifier's
  -- deliberately-not-proved design; see docstring and the NOTE on
  -- H0_global_sections_unconditional.

/-- **Paper §6 falsifier 2.** Symmetric statement for Cornucopia: a
    non-empty `.axiomDischarged` bucket should produce a non-trivial
    Ĥ². Paper: "If Ĥ² is empty but GUT-style Cornucopia persists, the
    correspondence fails." -/
axiom correspondence_falsifier_axiom_discharged_to_H2
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_axdis_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.axiomDischarged) : Prop

/-- **UNCONDITIONAL correspondence_falsifier_axiom_discharged_to_H2 —
    UNDISCHARGEABLE AS TYPED, AND IN TENSION WITH THE FALSIFIER DESIGN
    (status corrected s647; was "OPEN").**

    Same two problems as
    `correspondence_falsifier_specified_to_H1_unconditional`, stated
    plainly: (1) the conclusion is `Nonempty` of an opaque axiom-schema,
    which no cohomology build can inhabit without a new axiom (the s579
    AVOID pattern); (2) the universal claim contradicts the falsifier's
    deliberately-not-proved design — the §6 correspondence is supposed
    to be able to FAIL under this hypothesis. Retained as a marker
    (referenced in session records); the real resolution is to replace
    the axiom-schema with a definitional `Prop`, then restate or delete
    this companion. See `H0_global_sections_unconditional` for the full
    rationale. -/
theorem correspondence_falsifier_axiom_discharged_to_H2_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_axdis_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.axiomDischarged) :
    Nonempty (correspondence_falsifier_axiom_discharged_to_H2
      G classify h_axdis_nonempty) := by
  sorry
  -- NOTE: s647 honesty correction — UNDISCHARGEABLE AS TYPED (opaque
  -- axiom-schema head) and in tension with the falsifier's
  -- deliberately-not-proved design; see docstring and the NOTE on
  -- H0_global_sections_unconditional.

-- ─────────────────────────────────────────────────────────────────
-- Agenda record — the future-Tier-4 entry point
-- ─────────────────────────────────────────────────────────────────

/-- Collects the three §6 propositions and the two §6 falsifiers into
    a single structure. Future full-Tier-4 work can instantiate this
    structure with real proofs (or with sorry-carrying theorems
    promoted from the axioms above).

    **Interpretation note.** This structure is a *typed record* of
    the paper's §6 claims. Inhabitants of this structure
    collectively commit to:
    - stating what H⁰/Ĥ¹/Ĥ² are (the three propositions);
    - stating when the correspondence fails (the two falsifiers);
    all for a specific module DAG and classifier-restriction. Present
    usage: no inhabitants; the type is available for future
    instantiation. -/
structure SheafOfSorriesAgenda where
  /-- The module DAG the cohomology is over. -/
  graph : ModuleDAG
  /-- The classifier-restriction (per-module list of (decl, bucket)). -/
  classify : ClassifierRestriction
  /-- §6 Proposition 6.1: what H⁰ is. -/
  H0_claim : Prop := H0_global_sections_axiom graph classify
  /-- §6 Proposition 6.2: what Ĥ¹ is (and its link to Blocked). -/
  H1_claim : Prop := H1_cech_blocked_axiom graph classify
  /-- §6 Proposition 6.3: what Ĥ² is (and its link to Cornucopia). -/
  H2_claim : Prop := H2_cech_cornucopia_axiom graph classify

/-- Regression footer: the five claim-shapes are registered. -/
def registeredClaims : List String :=
  [ "H0_global_sections_axiom"
  , "H1_cech_blocked_axiom"
  , "H2_cech_cornucopia_axiom"
  , "correspondence_falsifier_specified_to_H1"
  , "correspondence_falsifier_axiom_discharged_to_H2" ]

example : registeredClaims.length = 5 := rfl

/-- Regression footer: the five `*_unconditional` companions (session
    468 witness-depth lift per s247 template; status corrected s647).
    Each companion is an explicit `Nonempty (axiom-applied-to-args)`
    existential alongside the `Prop`-valued axiom-schema — and, per the
    s647 audit, each is UNDISCHARGEABLE AS TYPED (an opaque axiom-schema
    has no inhabitants any build could construct), so the sorrys are
    retained as honest markers rather than open work items. The
    registration here keeps the companions visible to import-time
    regression checks. -/
def registeredUnconditionalCompanions : List String :=
  [ "H0_global_sections_unconditional"
  , "H1_cech_blocked_unconditional"
  , "H2_cech_cornucopia_unconditional"
  , "correspondence_falsifier_specified_to_H1_unconditional"
  , "correspondence_falsifier_axiom_discharged_to_H2_unconditional" ]

example : registeredUnconditionalCompanions.length = 5 := rfl

example :
    registeredClaims.length = registeredUnconditionalCompanions.length :=
  rfl

end PhysProof.Metatheory.SheafOfSorries
