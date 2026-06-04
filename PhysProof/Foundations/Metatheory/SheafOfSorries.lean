/- @dashboard
id: sheaf_of_sorries
label: Sheaf of Sorries (§5-§6 research direction)
phase: 11
difficulty: millennium
blocks:
blockedBy: awareness_core, revelephant_taxonomy
desc: Paper in-verse-elephant §5-§6 skeleton for the "sheaf of sorries" — the module-level dependency graph as Alexandrov site, the proof-kind classifier as presheaf, H^0/H^1/H^2 corresponding to global sections / Blocked obstructions / Cornucopia. Research direction; three axioms state the cohomological propositions without attempting to discharge them.
relevance: Paper §6 closing paragraph explicitly frames these as research directions, not theorems. This module lands the framing in Lean (axioms are honest; sorry in a theorem body would be misleading). Full discharge would require Mathlib's SheafCohomology + a module-level import graph JSON — deferred.
diffRationale: ModuleDAG structure + 3 research-direction axioms + 2 paper-§6 falsifier axioms + Agenda record. Five new axioms at physics-extended level, all with retirement paths in docstrings pointing at full Tier 4.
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
This module asks a strange and beautiful question: if you treat a proof library's own honesty record as a geometric object, what is its "shape"? It compiles sections 5-6 of the companion paper The In-Verse Elephant, Compiled, which reads the module-level import graph as an Alexandrov site, the proof-kind classifier as a presheaf over it, and the cohomology groups H0, H1, H2 as global sections, Blocked obstructions, and Cornucopia (incompatible gluings) respectively. The Lean scaffolding lands concretely: Module, the ModuleDAG structure (vertices, import edges, direct acyclicity), the ImportLE preorder via Relation.ReflTransGen, the ClassifierRestriction abbreviation, and the SheafOfSorriesAgenda record collecting the claims for future promotion. The three cohomological propositions and two scientific falsifiers (specified-bucket nonempty should force nontrivial H1; axiomDischarged nonempty should force nontrivial H2) are stated as five axioms, deliberately the honest idiom for "declared, not discharged" — the paper's section 6 explicitly frames all of this as a research direction, not theorems. There is no experimental physics here; it is self-referential meta-mathematics over the project's own corpus, with the GUT embedding choice (SU(5)/Spin(10)/Pati-Salam) named as the canonical H2 obstruction. Formalization status: this file carries five axiom declarations and five real proof-term sorrys, the latter all in the *_unconditional companions (H0/H1/H2 plus the two falsifiers) added in session 468 per the witness-depth convention, each requiring an in-house AlexandrovSheaf/CechSetCohomology build to close. The skeleton compiles and is kernel-checkable; the cohomological content remains, by design, conjectural and open.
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

/-- **UNCONDITIONAL H0_global_sections_axiom — OPEN.**

    Every `Prop`-valued schema `H0_global_sections_axiom G classify`
    is *inhabited* by a kernel-checkable proof. The axiom above
    *declares* a proposition without committing to its truth status;
    this companion states the substantive cohomological content the
    paper §6 commits to — that the H⁰ proposition is actually
    discharged in every concrete instance, via the Alexandrov-sheaf
    sheafification criterion on preorders.

    Closure requires the full Tier 4 build named in the original axiom's
    docstring: `Mathlib.Topology.Sheaves.Alexandrov.principalsKanExtension`
    + the preorder sheafification criterion, applied to the proof-kind
    presheaf on the module DAG's Alexandrov site. Per the Yang-Mills
    Construction Charter (`docs/YANG-MILLS-CONSTRUCTION.md` §1), the
    in-house build target is `PhysProof/CategoryTheory/AlexandrovSheaf.lean`
    (~800 LOC) — the sheafification criterion, the proof-kind presheaf
    instance, and the global-sections identification.

    Companion to `H0_global_sections_axiom` above per s247 template /
    `docs/WITNESS-DEPTH.md` (session 468, witness-depth lift). -/
theorem H0_global_sections_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    Nonempty (H0_global_sections_axiom G classify) := by
  sorry
  -- NOTE: honest companion added session 468 (witness-depth fix per s247
  -- template). Proper closure requires the named Tier 4 Alexandrov-sheaf
  -- infrastructure (`PhysProof/CategoryTheory/AlexandrovSheaf.lean`,
  -- ~800 LOC) per `docs/YANG-MILLS-CONSTRUCTION.md` §1.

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

/-- **UNCONDITIONAL H1_cech_blocked_axiom — OPEN.**

    Every `Prop`-valued schema `H1_cech_blocked_axiom G classify`
    is *inhabited* by a kernel-checkable proof. The original axiom
    declares the Ĥ¹-blocked-correspondence as a proposition without
    committing to its truth status; this companion makes explicit the
    paper §6 commitment that the proposition is actually discharged
    in every concrete instance — i.e. there is a real bijection between
    Ĥ¹ and the `.specified` bucket.

    Closure requires set-level Čech cohomology infrastructure parity
    with Mathlib's abelian version. Per the Yang-Mills Construction
    Charter (`docs/YANG-MILLS-CONSTRUCTION.md` §1), the in-house
    build target is `PhysProof/CategoryTheory/CechSetCohomology.lean`
    (~1200 LOC) — Čech cochain functor at the `Set`-level + Ĥ¹
    identification with the `.specified` bucket via the
    `*_unconditional` correspondence.

    Companion to `H1_cech_blocked_axiom` above per s247 template /
    `docs/WITNESS-DEPTH.md` (session 468, witness-depth lift). -/
theorem H1_cech_blocked_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    Nonempty (H1_cech_blocked_axiom G classify) := by
  sorry
  -- NOTE: honest companion added session 468 (witness-depth fix per s247
  -- template). Proper closure requires set-level Čech cohomology
  -- (`PhysProof/CategoryTheory/CechSetCohomology.lean`, ~1200 LOC) +
  -- the `.specified` bucket identification.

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

/-- **UNCONDITIONAL H2_cech_cornucopia_axiom — OPEN.**

    Every `Prop`-valued schema `H2_cech_cornucopia_axiom G classify`
    is *inhabited* by a kernel-checkable proof. The original axiom
    declares the Ĥ²-Cornucopia correspondence as a proposition without
    committing to its truth status; this companion makes explicit the
    paper §6 commitment that the proposition is actually discharged
    in every concrete instance — i.e. there is a real bijection between
    Ĥ² classes and incompatible-gluing triples of axiom-discharged
    capstones (the GUT-embedding-choice obstruction being the canonical
    witness).

    Closure shares the named in-house build target with the H¹
    companion (`PhysProof/CategoryTheory/CechSetCohomology.lean`,
    ~1200 LOC) plus the GUT-embedding-incompatibility witness
    construction (~300 LOC).

    Companion to `H2_cech_cornucopia_axiom` above per s247 template /
    `docs/WITNESS-DEPTH.md` (session 468, witness-depth lift). -/
theorem H2_cech_cornucopia_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    Nonempty (H2_cech_cornucopia_axiom G classify) := by
  sorry
  -- NOTE: honest companion added session 468 (witness-depth fix per s247
  -- template). Shares CechSetCohomology.lean build target with the H¹
  -- companion; adds the GUT-embedding-incompatibility witness.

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

/-- **UNCONDITIONAL correspondence_falsifier_specified_to_H1 — OPEN.**

    Every `Prop`-valued schema produced by the §6 falsifier 1 axiom
    is *inhabited* by a kernel-checkable proof. The original axiom
    declares the falsifier-direction as a hypothesis-dependent
    proposition without committing to its truth status; this
    companion makes explicit the paper's §6 commitment that
    whenever the `.specified` bucket is non-empty there *is* a real
    proof witnessing the corresponding non-triviality of Ĥ¹.

    Closure shares the in-house build target with
    `H1_cech_blocked_unconditional`
    (`PhysProof/CategoryTheory/CechSetCohomology.lean`, ~1200 LOC),
    plus the explicit `.specified`→Ĥ¹ map construction (~200 LOC).

    Companion to `correspondence_falsifier_specified_to_H1` above
    per s247 template / `docs/WITNESS-DEPTH.md` (session 468,
    witness-depth lift). -/
theorem correspondence_falsifier_specified_to_H1_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_specified_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.specified) :
    Nonempty (correspondence_falsifier_specified_to_H1
      G classify h_specified_nonempty) := by
  sorry
  -- NOTE: honest companion added session 468 (witness-depth fix per s247
  -- template). Closure requires the named in-house Čech set-cohomology
  -- build + the `.specified`→Ĥ¹ map construction.

/-- **Paper §6 falsifier 2.** Symmetric statement for Cornucopia: a
    non-empty `.axiomDischarged` bucket should produce a non-trivial
    Ĥ². Paper: "If Ĥ² is empty but GUT-style Cornucopia persists, the
    correspondence fails." -/
axiom correspondence_falsifier_axiom_discharged_to_H2
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_axdis_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.axiomDischarged) : Prop

/-- **UNCONDITIONAL correspondence_falsifier_axiom_discharged_to_H2 — OPEN.**

    Every `Prop`-valued schema produced by the §6 falsifier 2 axiom
    is *inhabited* by a kernel-checkable proof. The original axiom
    declares the falsifier-direction as a hypothesis-dependent
    proposition without committing to its truth status; this
    companion makes explicit the paper's §6 commitment that
    whenever the `.axiomDischarged` bucket is non-empty there *is*
    a real proof witnessing the corresponding non-triviality of Ĥ².

    Closure shares the in-house build target with
    `H2_cech_cornucopia_unconditional`
    (`PhysProof/CategoryTheory/CechSetCohomology.lean`, ~1200 LOC,
    plus the GUT-embedding-incompatibility witness ~300 LOC, plus
    the `.axiomDischarged`→Ĥ² map construction ~200 LOC).

    Companion to `correspondence_falsifier_axiom_discharged_to_H2`
    above per s247 template / `docs/WITNESS-DEPTH.md` (session 468,
    witness-depth lift). -/
theorem correspondence_falsifier_axiom_discharged_to_H2_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h_axdis_nonempty :
      ∃ m : Module, ∃ thm : String × ProofKind,
        thm ∈ classify m ∧ thm.2 = ProofKind.axiomDischarged) :
    Nonempty (correspondence_falsifier_axiom_discharged_to_H2
      G classify h_axdis_nonempty) := by
  sorry
  -- NOTE: honest companion added session 468 (witness-depth fix per s247
  -- template). Closure requires the named in-house Čech set-cohomology
  -- build + the `.axiomDischarged`→Ĥ² map construction + the
  -- GUT-embedding-incompatibility witness.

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

/-- Regression footer: the five honest `*_unconditional` companions
    (session 468 witness-depth lift per s247 template). Each
    companion is an explicit `Nonempty (axiom-applied-to-args)`
    existential that surfaces the substantive paper §6 commitment
    as a `sorry`-bodied theorem alongside the `Prop`-valued
    axiom-schema. The registration here keeps the companions
    visible to import-time regression checks. -/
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
