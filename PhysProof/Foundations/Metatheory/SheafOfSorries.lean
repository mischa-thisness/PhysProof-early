/- @dashboard
id: sheaf_of_sorries
label: Sheaf of Sorries (§5-§6 research direction)
phase: 11
difficulty: millennium
blocks:
blockedBy: awareness_core, revelephant_taxonomy, cech_set_cohomology
desc: Paper in-verse-elephant §5-§6 formalization of the "sheaf of sorries" — the module-level dependency graph as Alexandrov site, the proof-kind classifier as presheaf, H^0/H^1/H^2 corresponding to global sections / Blocked obstructions / Cornucopia. Session 711 Tier-4 promotion — the three cohomological propositions are definitional Props delegating to CategoryTheory/CechSetCohomology.lean, with PROVED companions at H0 (every compatible family glues), H1 (kernel-checked hollow-triangle cocycle that is not a coboundary) and — since s713 — H2 (hollow-tetrahedron 2-cocycle that is not a 2-coboundary); the two paper-§6 falsifier axioms remain deliberately unproved.
relevance: Paper §6 closing paragraph explicitly frames the cohomology as a research direction. The s306 skeleton stated it in axiom form; the s711 promotion follows the s647 audit's own resolution path — replace the opaque axiom-schemas with definitional Props, then restate the companions — while preserving the two falsifier axioms as the honest not-attempted core.
diffRationale: ModuleDAG structure + 3 definitional cohomology Props (promoted from axiom-schemas, s711) + 2 paper-§6 falsifier axioms + Agenda record. The falsifier axioms stay at physics-extended level with their s647 UNDISCHARGEABLE-AS-TYPED companions untouched; of the three restated H-companions, all three are now genuine theorems — H0 and H1 (s711), H2 via the s713 hollow-tetrahedron witness.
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
This module asks a strange and beautiful question: if you treat a proof library's own honesty record as a geometric object, what is its "shape"? It compiles sections 5-6 of the companion paper The In-Verse Elephant, Compiled, which reads the module-level import graph as an Alexandrov site, the proof-kind classifier as a presheaf over it, and the cohomology groups H0, H1, H2 as global sections, Blocked obstructions, and Cornucopia (incompatible gluings) respectively. The Lean scaffolding lands concretely: Module, the ModuleDAG structure (vertices, import edges, direct acyclicity), the ImportLE preorder via Relation.ReflTransGen, the ClassifierRestriction abbreviation, and the SheafOfSorriesAgenda record. Session 711 delivered the promotion four sessions of postmortems had named: the three cohomological propositions are no longer opaque axiom-schemas but definitional Props delegating to the in-house set-level Cech module (CategoryTheory/CechSetCohomology.lean). H0GlobalSections is the genuine sheaf condition on the principal down-set cover — proved for every DAG and every classifier via a choice-based gluing construction — while H1CechBlocked and H2CechCornucopia state the paper's correspondence as an iff between nerve-cohomology nontriviality and nonemptiness of the specified / axiomDischarged buckets. The restated H1 companion is proved by a kernel-checked witness: a six-vertex hollow-triangle DAG whose genuine-to-specified swap cocycle provably cannot be untwisted by any 0-cochain. The H2 companion, scoped on paper in session 711, was proved in session 713: an eight-vertex hollow-tetrahedron DAG (four tops, four leaves, one per 3-element subset) whose nerve is the boundary of the 3-simplex carries a kernel-checked 2-cocycle — the swap on one face — that provably is not a 2-coboundary, the four face constraints eliminating any candidate 1-cochain to force the swap to be the identity. A clearly-labeled degenerate satisfiability theorem on the empty DAG stands alongside it. The two scientific falsifiers from paper section 6 remain deliberately unproved axioms with their s647-corrected undischargeable companions untouched — the correspondence is supposed to be able to FAIL under their hypotheses, and proving them would falsify the paper's honest disclaimer. The live-graph H1 question, left open here since s306, was answered in session 879 in two registers: computed globally — the swap-coefficient (F2) H1 of the full 387-module import nerve is trivial, with no cone point, yet the nerve carries 3018 hollow triangles, so the local obstruction motif is real — and kernel-checked locally, in LiveImportHollow.lean, where the smallest live motif (three roots whose down-sets pairwise meet at the Linter, the pure-kernel guard, and Brainfuck, with empty triple intersection) carries a proved not-a-coboundary swap cocycle. A full-scale kernel certificate of the global computation remains open, as does the full-Perm-coefficient question; the GUT embedding choice (SU(5)/Spin(10)/Pati-Salam) is still the canonical intended H2 obstruction.
-/

/- PLAIN
Imagine a library where every book is stamped **fully verified**, **verified but leaning on an assumption**, or **unfinished**, and you ask whether those stamps fit together consistently across the whole building — or whether some shelves quietly disagree with their neighbors. This file used to only write that question down; since session 711 the measuring device exists: it is proved that consistent shelf-labels always merge into one building-wide catalogue, and small witness buildings are exhibited where the label-translations provably cannot be reconciled — a three-shelf loop whose pairwise translations twist (session 711), and a four-shelf building whose trios all agree yet whose whole-sphere assignment carries an undoable twist (session 713). What stays deliberately open is whether THIS library's real shelves show that twist — the two falsifier statements remain unproved on purpose.
confidence: 67
breaks: The shelf metaphor still hides the engine — the twist is measured by nerve cocycles with one constant relabeling per shelf-pair, not book-by-book translations — and the twisted three-shelf building is a toy witness, not the project's own import graph, whose cohomology remains conjectural.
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
import PhysProof.CategoryTheory.CechSetCohomology
import Mathlib.Util.AssertNoSorry

/-!
# PhysProof.Foundations.Metatheory.SheafOfSorries

**Research direction, promoted skeleton.** Paper *The In-Verse
Elephant, Compiled* §6 closing paragraph:

> "We emphasise: these are *research directions*, not proved theorems.
> The sheaf of sorries is a real object in the sense that the
> classifier exists, the presheaf structure is well-defined, and the
> dependency graph is available as a JSON file served at
> `/api/intelligence`. The cohomological content is conjectural."

Session 306 landed that framing as a five-axiom skeleton. **Session
711 delivered the promised Tier-4 promotion**: the three §6
cohomological propositions (H⁰, Ĥ¹, Ĥ²) are now **definitional
Props** delegating to the in-house set-level Čech module
`PhysProof/CategoryTheory/CechSetCohomology.lean`, exactly per the
resolution path the s647 audit wrote into the old docstrings
("replace the axiom-schema with a definitional `Prop`, then restate
or delete the companions"). The retired axiom-schemas are REMOVED —
a definition replacing a schema is honest retirement, not
discharge-against-itself.

## What changed in the s711 promotion

- `H0GlobalSections` — classify is a global section of the principal
  down-set cover AND the cover has the degree-0 gluing property.
  Companion `H0_global_sections_unconditional` is now a **genuine
  theorem** (choice-based gluing, `CechSet.gluingProperty_holds`).
- `H1CechBlocked` — Ĥ¹ of the down-set nerve (coefficients: bucket
  reassignments `Equiv.Perm ProofKind`) is nontrivial iff the
  `.specified` bucket is inhabited. Companion restated existentially
  and **proved nondegenerately** via the hollow-triangle witness
  (`CechSet.TriangleWitness.h1Nontrivial_triangle`).
- `H2CechCornucopia` — same shape at degree 2 for `.axiomDischarged`.
  Companion restated and **proved nondegenerately** via the tetrahedron
  witness (s713, `CechSet.TetrahedronWitness.h2Nontrivial_tetrahedron`);
  a clearly-labeled degenerate satisfiability theorem is also proved on
  the empty DAG.
- The two paper-§6 falsifier axioms and their s647-marked companions
  are **untouched, deliberately**: the correspondence is supposed to
  be able to FAIL under their hypotheses (see below). The LIVE-graph
  Ĥ¹ question was resolved in s879 at two levels — computed globally
  trivial over the swap (F₂) coefficients yet locally motif-bearing
  (3018 hollow triangles), with the smallest live motif kernel-checked
  in `Foundations/Metatheory/LiveImportHollow.lean`; a full-scale
  kernel certificate stays open.

## What lands (unchanged scaffolding)

- `Module : Type := String` — Lean modules as string names for this
  abstract development.
- `ModuleDAG` structure — vertices, edges, acyclicity.
- `ImportLE` — preorder on modules induced by reverse-reachability.
- Two paper-§6 falsifier axioms naming the explicit scientific
  falsifiers the paper enumerates.
- `SheafOfSorriesAgenda` record — now instantiable with real content
  (see the `triangleDAG` example).

## Paper's two scientific falsifiers (§6 closing paragraph)

1. "If Ĥ¹ is empty but specified is non-empty, the correspondence fails."
2. "If Ĥ² is empty but GUT-style Cornucopia persists, the correspondence fails."

Both are stated below as axioms. Their purpose is to pin the paper's
honest disclaimer into the source — the correspondence is supposed to
FAIL under these two conditions, and the framework should know it.
-/

namespace PhysProof.Metatheory.SheafOfSorries

open PhysProof.Awareness
open PhysProof.CategoryTheory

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
-- Promoted cohomological propositions (paper §6 props 6.1, 6.2, 6.3;
-- axiom-schemas s306 → definitional Props s711)
-- ─────────────────────────────────────────────────────────────────

/-- The Čech module's down-set membership is definitionally the
    `ImportLE` preorder read in the opposite argument order: `v` lies
    in the principal down-set of `m` iff `v ≤ m` under `ImportLE`. -/
theorem memDown_iff_importLE (G : ModuleDAG) (m v : Module) :
    CechSet.MemDown G.imports m v ↔ ImportLE G v m :=
  Iff.rfl

/-- **Paper §6 Proposition 6.1 — H⁰ = global sections.** PROMOTED
    (opaque axiom-schema `H0_global_sections_axiom` s306 →
    definitional Prop s711; the schema is removed, per its own
    docstring's resolution path).

    `classify` is a global section of the principal down-set cover of
    `G` (its restrictions agree on overlaps — the paper's "bucket
    decisions that do not depend on which sub-DAG we restrict to"),
    AND the cover has the degree-0 gluing property: every compatible
    family of local classifier assignments extends to a global one.

    Paper §6: "Session 270's scanner fix (51 phantom edges) was the
    observation that a prior `H⁰` was not a genuine global section:
    on some overlaps, the assignment disagreed with itself." That
    failure shape — independently assigned local data disagreeing on
    an overlap — is exhibited concretely in
    `CechSet.PairWitness.phantomFamily_not_compatible`.

    Honesty note: the first conjunct is automatic for any bona fide
    function (`CechSet.isGlobalSection_of_fun` — the set-level
    presheaf of functions is flasque); the mathematical content is
    the gluing conjunct, proved by a genuine choice-based
    construction (`CechSet.gluingProperty_holds`). -/
def H0GlobalSections (G : ModuleDAG) (classify : ClassifierRestriction) : Prop :=
  CechSet.IsGlobalSection G.imports G.modules classify ∧
  CechSet.GluingProperty G.imports G.modules (List (String × ProofKind))

/-- **UNCONDITIONAL H⁰ — PROVED (s711; restated against the
    definitional Prop).**

    History: the s468 companion stated `Nonempty` of the opaque
    axiom-schema; the s647 audit marked it UNDISCHARGEABLE AS TYPED
    and named the resolution path — replace the schema with a
    definitional `Prop`, then restate the companion. Session 711 did
    exactly that, and the restated statement is a genuine theorem for
    EVERY module DAG and EVERY classifier: restrictions of a global
    classifier agree on overlaps, and every compatible family of
    local sections glues (set-level sheaf condition, choice-based). -/
theorem H0_global_sections_unconditional
    (G : ModuleDAG) (classify : ClassifierRestriction) :
    H0GlobalSections G classify :=
  ⟨CechSet.isGlobalSection_of_fun G.imports G.modules classify,
   CechSet.gluingProperty_holds G.imports G.modules _⟩

/-- **Paper §6 Proposition 6.2 — Ĥ¹ = Blocked obstructions.** PROMOTED
    (opaque axiom-schema `H1_cech_blocked_axiom` s306 → definitional
    Prop s711; the schema is removed).

    The paper's correspondence at the Prop level: the first Čech
    set-cohomology of the down-set cover of `G` — coefficients in
    honest-count bucket reassignments, `Equiv.Perm ProofKind` — is
    nontrivial **iff** the classifier's `.specified` bucket is
    inhabited somewhere on `G`. Corresponds to Jaimungal's phenomenon
    B (Blocked).

    Honesty note: this is the *coarse* (nontrivial-iff-nonempty)
    shadow of the paper's element-level claim ("non-trivial elements
    are precisely the `.specified`-form theorems whose companions
    carry sorry"). The element-level bijection remains open. Whether
    the LIVE project import graph satisfies this Prop is still not
    kernel-decided, but s879 computed the left side's abelian shadow:
    over the swap (F₂) coefficients the full 387-module nerve has
    TRIVIAL Ĥ¹ while the `.specified` bucket is nonempty — the
    antecedent of falsifier axiom 1 below, modulo the F₂-vs-full-Perm
    gap and the computed-not-kernel-checked status. What IS
    kernel-checked on live data is the smallest hollow-triangle motif
    (`Foundations/Metatheory/LiveImportHollow.lean`). -/
def H1CechBlocked (G : ModuleDAG) (classify : ClassifierRestriction) : Prop :=
  CechSet.H1Nontrivial G.imports G.modules (Equiv.Perm ProofKind) ↔
    ∃ m ∈ G.modules, ∃ t ∈ classify m, t.2 = ProofKind.specified

/-- **Paper §6 Proposition 6.3 — Ĥ² = Cornucopia / incompatible
    gluings.** PROMOTED (opaque axiom-schema
    `H2_cech_cornucopia_axiom` s306 → definitional Prop s711; the
    schema is removed).

    Coarse Prop-level correspondence at degree 2: the second Čech
    set-cohomology of the down-set cover is nontrivial iff the
    `.axiomDischarged` bucket is inhabited somewhere on `G`. The
    canonical intended instance is the GUT embedding choice (SU(5),
    Spin(10), Pati-Salam). Same honesty note as `H1CechBlocked`;
    additionally, for nonabelian coefficients the degree-2 cocycle
    identity is a fixed convention (see the CechSetCohomology module
    header). -/
def H2CechCornucopia (G : ModuleDAG) (classify : ClassifierRestriction) : Prop :=
  CechSet.H2Nontrivial G.imports G.modules (Equiv.Perm ProofKind) ↔
    ∃ m ∈ G.modules, ∃ t ∈ classify m, t.2 = ProofKind.axiomDischarged

-- ─────────────────────────────────────────────────────────────────
-- Witness DAGs and the restated Ĥ¹ / Ĥ² companions
-- ─────────────────────────────────────────────────────────────────

/-- The hollow-triangle witness graph packaged as a `ModuleDAG`: six
    vertices `a, b, c, p, q, r` with `a, b → p`, `b, c → q`,
    `c, a → r`; the cover is indexed by the three top modules. Its
    down-set nerve is a hollow triangle — pairwise overlaps, empty
    triple intersection — the minimal loop no 2-simplex fills. -/
def triangleDAG : ModuleDAG where
  modules := CechSet.TriangleWitness.tops
  imports := CechSet.TriangleWitness.edges
  acyclic := CechSet.TriangleWitness.edges_irrefl

/-- The empty module DAG (no vertices, no imports) — used only by the
    clearly-labeled degenerate satisfiability instance below. -/
def emptyDAG : ModuleDAG where
  modules := []
  imports := fun _ _ => False
  acyclic := fun _ h => h

/-- The hollow-tetrahedron witness graph packaged as a `ModuleDAG`:
    eight vertices — four top modules `a, b, c, d` and four leaves,
    one per 3-element subset of the tops (`p` for `{a,b,c}`, `q` for
    `{a,b,d}`, `r` for `{a,c,d}`, `s` for `{b,c,d}`). Every triple of
    down-sets meets at its subset's leaf; the quadruple intersection
    is empty — the nerve is the boundary of the 3-simplex (an S²),
    all four 2-faces present with no 3-simplex to fill them. -/
def tetrahedronDAG : ModuleDAG where
  modules := CechSet.TetrahedronWitness.tops
  imports := CechSet.TetrahedronWitness.edges
  acyclic := CechSet.TetrahedronWitness.edges_irrefl

/-- **UNCONDITIONAL Ĥ¹ — PROVED (s711; restated against the
    definitional Prop, existentially and nondegenerately).**

    History: `Nonempty` of the opaque schema, marked UNDISCHARGEABLE
    AS TYPED by s647. Restated per the audit's resolution path: there
    EXISTS a module DAG and classifier realizing the Blocked
    correspondence, with the Ĥ¹-nontriviality conjunct exhibited
    separately so the proof cannot be the degenerate
    both-sides-false instance. The witness is `triangleDAG`, whose
    genuine-to-specified swap 1-cocycle provably cannot be untwisted
    by any 0-cochain (`CechSet.TriangleWitness`), paired with a
    classifier that grades a theorem `.specified`.

    What this does NOT prove: anything about the live PhysProof
    import graph. That question was answered in s879 at motif level —
    `Foundations/Metatheory/LiveImportHollow.lean` kernel-checks the
    smallest live hollow triangle — and computed globally (swap-
    coefficient Ĥ¹ trivial; NOT kernel-checked); the correspondence-
    level question stays with falsifier axiom 1 below, deliberately
    unproved. -/
theorem H1_cech_blocked_unconditional :
    ∃ (G : ModuleDAG) (classify : ClassifierRestriction),
      H1CechBlocked G classify ∧
      CechSet.H1Nontrivial G.imports G.modules (Equiv.Perm ProofKind) := by
  refine ⟨triangleDAG, fun _ => [("blocked_exhibit", ProofKind.specified)],
    ?_, CechSet.TriangleWitness.h1Nontrivial_triangle⟩
  unfold H1CechBlocked
  refine iff_of_true CechSet.TriangleWitness.h1Nontrivial_triangle ?_
  exact ⟨"a", by change "a" ∈ CechSet.TriangleWitness.tops; decide,
    ("blocked_exhibit", ProofKind.specified), by simp, rfl⟩

/-- **Satisfiability of the Ĥ² correspondence — degenerate instance,
    PROVED (s711).** The empty DAG with the empty classifier
    satisfies `H2CechCornucopia` with both sides false: the empty
    cover has trivial Ĥ² (`CechSet.h2_trivial_nil`) and no bucket is
    inhabited. Clearly labeled: this shows the definitional Prop is
    satisfiable and nothing more — the nondegenerate instance is
    `H2_cech_cornucopia_unconditional` below (proved s713). -/
theorem H2_cech_cornucopia_satisfiable :
    ∃ (G : ModuleDAG) (classify : ClassifierRestriction),
      H2CechCornucopia G classify := by
  refine ⟨emptyDAG, fun _ => [], ?_⟩
  unfold H2CechCornucopia
  refine iff_of_false (CechSet.h2_trivial_nil _ _) ?_
  rintro ⟨m, hm, -⟩
  simp [emptyDAG] at hm

/-- **UNCONDITIONAL Ĥ² — PROVED (restated s711; witness built s713).**

    History: `Nonempty` of the opaque schema (s306) was marked
    UNDISCHARGEABLE AS TYPED by the s647 audit; s711 promoted the
    schema to the definitional Prop and restated this companion in
    the same existential-plus-nontriviality form as the proved Ĥ¹
    companion, scoping the witness on paper; s713 built it.

    The witness is the hollow tetrahedron
    (`CechSet.TetrahedronWitness`): four top modules `a, b, c, d` and
    four leaves, one shared by each 3-element subset of the tops, so
    every triple of down-sets meets while the quadruple intersection
    is empty — the nerve is the boundary of the 3-simplex (an S²).
    The 2-cocycle assigning the genuine-to-specified swap to the
    `(a,b,c)` face and `1` to the other three faces is kernel-checked
    unconstrained (the 24 distinct-top quadruple tests are vacuous by
    `no_common_abcd`; all 232 degenerate tests collapse to even
    powers of the involution) but NOT a 2-coboundary: the four face
    constraints on a candidate 1-cochain successively eliminate to
    force `swap = 1`, contradiction (`wT_not_isTwoCoboundary`).

    The classifier grades one exhibit theorem `.axiomDischarged`, so
    both sides of the `H2CechCornucopia` iff hold — the nerve has a
    genuine degree-2 obstruction AND the Cornucopia bucket is
    inhabited. NOT closed via the degenerate empty-DAG route (that
    instance is honestly recorded in `H2_cech_cornucopia_satisfiable`
    above); the second conjunct forbids it. -/
theorem H2_cech_cornucopia_unconditional :
    ∃ (G : ModuleDAG) (classify : ClassifierRestriction),
      H2CechCornucopia G classify ∧
      CechSet.H2Nontrivial G.imports G.modules (Equiv.Perm ProofKind) := by
  refine ⟨tetrahedronDAG,
    fun _ => [("cornucopia_exhibit", ProofKind.axiomDischarged)], ?_,
    CechSet.TetrahedronWitness.h2Nontrivial_tetrahedron⟩
  unfold H2CechCornucopia
  refine iff_of_true CechSet.TetrahedronWitness.h2Nontrivial_tetrahedron ?_
  exact ⟨"a", by change "a" ∈ CechSet.TetrahedronWitness.tops; decide,
    ("cornucopia_exhibit", ProofKind.axiomDischarged), by simp, rfl⟩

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
  -- HONEST_OPEN_GAP — permanent-by-design (s711 reclassification; paper §6).
  -- DO NOT DISCHARGE: a falsifier must remain falsifiable — proving this
  -- universal companion would undercut the paper's §6 honest disclaimer.
  -- s647 honesty correction — UNDISCHARGEABLE AS TYPED (opaque axiom-schema
  -- head); real resolution = the definitional-Prop restructure (the H0/H1/H2
  -- promotion landed s711; the falsifier direction stays stated-not-proved).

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
  -- HONEST_OPEN_GAP — permanent-by-design (s711 reclassification; paper §6).
  -- DO NOT DISCHARGE: a falsifier must remain falsifiable — proving this
  -- universal companion would undercut the paper's §6 honest disclaimer.
  -- s647 honesty correction — UNDISCHARGEABLE AS TYPED (opaque axiom-schema
  -- head); real resolution = the definitional-Prop restructure (the H0/H1/H2
  -- promotion landed s711; the falsifier direction stays stated-not-proved).

-- ─────────────────────────────────────────────────────────────────
-- Agenda record — the future-Tier-4 entry point
-- ─────────────────────────────────────────────────────────────────

/-- Collects the three §6 propositions and the two §6 falsifiers into
    a single structure.

    **Interpretation note.** This structure is a *typed record* of
    the paper's §6 claims. Inhabitants of this structure
    collectively commit to:
    - stating what H⁰/Ĥ¹/Ĥ² are (the three propositions — since s711
      definitional Props delegating to `CechSet`, no longer opaque
      schemas);
    - stating when the correspondence fails (the two falsifiers);
    all for a specific module DAG and classifier-restriction. Since
    s711 the type is genuinely instantiable with content (see the
    `triangleDAG` example below). -/
structure SheafOfSorriesAgenda where
  /-- The module DAG the cohomology is over. -/
  graph : ModuleDAG
  /-- The classifier-restriction (per-module list of (decl, bucket)). -/
  classify : ClassifierRestriction
  /-- §6 Proposition 6.1: what H⁰ is. -/
  H0_claim : Prop := H0GlobalSections graph classify
  /-- §6 Proposition 6.2: what Ĥ¹ is (and its link to Blocked). -/
  H1_claim : Prop := H1CechBlocked graph classify
  /-- §6 Proposition 6.3: what Ĥ² is (and its link to Cornucopia). -/
  H2_claim : Prop := H2CechCornucopia graph classify

-- The Agenda is now instantiable with real content: the
-- hollow-triangle witness DAG together with a classifier whose
-- `.specified` bucket realizes the Blocked correspondence, and whose
-- default H1_claim is PROVED (it is the iff inside
-- `H1_cech_blocked_unconditional`).
example : SheafOfSorriesAgenda :=
  { graph := triangleDAG
  , classify := fun _ => [("blocked_exhibit", ProofKind.specified)] }

/-- Regression footer: the five claim-shapes are registered — three
    definitional Props (promoted s711) and the two
    deliberately-unproved falsifier axioms. -/
def registeredClaims : List String :=
  [ "H0GlobalSections"
  , "H1CechBlocked"
  , "H2CechCornucopia"
  , "correspondence_falsifier_specified_to_H1"
  , "correspondence_falsifier_axiom_discharged_to_H2" ]

example : registeredClaims.length = 5 := rfl

/-- Regression footer: the five `*_unconditional` companions (s468
    witness-depth lift; status corrected s647; three restated against
    the definitional Props in s711). Post-promotion status:
    `H0_global_sections_unconditional` PROVED (every compatible family
    glues), `H1_cech_blocked_unconditional` PROVED (nondegenerate
    hollow-triangle witness), `H2_cech_cornucopia_unconditional`
    PROVED (s713 tetrahedron witness), and
    the two falsifier companions retained UNTOUCHED as the s647
    undischargeable markers — their axioms are deliberately unproved
    and their sorrys are deliberately kept. The registration keeps all
    five visible to import-time regression checks. -/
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

-- Inline regression: the promoted H⁰ companion applies to the
-- witness DAGs.
#check (H0_global_sections_unconditional triangleDAG fun _ => [])
#check (H0_global_sections_unconditional emptyDAG fun _ => [])

end PhysProof.Metatheory.SheafOfSorries

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Metatheory.SheafOfSorries
assert_no_sorry H0_global_sections_unconditional
assert_no_sorry H1_cech_blocked_unconditional
assert_no_sorry H2_cech_cornucopia_unconditional
end PhysProof.Metatheory.SheafOfSorries
-- ============================================================
