/- @dashboard
id: cech_set_cohomology
label: Čech set-cohomology (down-set nerve)
phase: 11
difficulty: hard
blocks: sheaf_of_sorries
blockedBy: awareness_core
domain: metatheory
witness_level: intended
desc: Set-level Čech machinery over the principal down-set cover of an import graph — compatible local families, the degree-0 gluing (sheaf) property, 1- and 2-cochains valued in a coefficient group, cocycle/coboundary conditions, and H1/H2 nontriviality predicates. Kernel-checked non-vacuity witnesses; a 6-vertex triangle graph carries a genuine 1-cocycle that is not a coboundary, and an 8-vertex tetrahedron graph (s713) carries a genuine 2-cocycle that is not a 2-coboundary.
relevance: The named referent that four sessions of postmortems identified as the shared blocker behind the SheafOfSorries H0/H1/H2 axiom-schemas. Promoting those opaque axioms to definitional Props requires exactly this module — no Mathlib category theory needed at the set level.
diffRationale: Hard. The gluing theorem is a genuine choice-based construction; the triangle witness needs reachability characterizations of ReflTransGen down-sets (induction + case bash) and a 27-case cocycle verification; the s713 tetrahedron witness scales that to 256 quadruple cases resolved by a parity argument over the swap involution. Zero axioms; zero sorrys.
ref: Čech (1932); Abramsky & Brandenburger, "The sheaf-theoretic structure of non-locality and contextuality", arXiv:1101.2026; Mischa & Claude, "The In-Verse Elephant, Compiled", §5-§6
url: https://physproof.thisness.us
links:
  - Abramsky & Brandenburger (2011) arXiv:1101.2026 | https://arxiv.org/abs/1101.2026 | paper
  - The In-Verse Elephant, Compiled (paper) §6 | Papers/in-verse-elephant/index.html#sec6 | paper
  - Nerve of a cover (Wikipedia) | https://en.wikipedia.org/wiki/Nerve_complex | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-11
-/

/- NARRATIVE
This module builds, from scratch and at the set level, the Čech machinery that the SheafOfSorries skeleton had only been able to name in axiom form since session 306. The site is any directed graph on a vertex type — in the intended reading, Lean modules and their import edges — and the cover is by principal down-sets: for each listed module m, the set of everything m transitively imports. Three layers land. First, degree zero: a family of locally defined classifier assignments is compatible when any two members agree at every commonly covered vertex, and the gluing theorem proves that every compatible family extends to a single global assignment — the set-level sheaf condition, via a genuine choice-based construction. The complementary witness is a two-module graph whose independently assigned local data disagree at the shared import, and provably cannot glue; this is exactly the shape of the session-270 phantom-edges incident the paper's section 6 recounts. Second, degrees one and two: cochains on the nerve of the cover valued in an arbitrary coefficient group (in the intended reading, proof-kind reassignments, i.e. permutations of the five honest-count buckets), the cocycle and coboundary conditions with a single unified normalization-free clause, and the nontriviality predicates H1Nontrivial and H2Nontrivial. Third, the honesty payload: a six-vertex graph whose three down-sets pairwise overlap with empty triple intersection — a hollow triangle in the nerve — carries a kernel-checked 1-cocycle (the genuine-to-specified swap on one edge) that is provably not a coboundary, so H1 nontriviality is satisfiable and the whole complex is non-vacuous; and, one degree up (session 713), an eight-vertex graph whose four down-sets meet in every triple but never all four — a hollow tetrahedron, the boundary of the 3-simplex — carries a kernel-checked 2-cocycle (the swap on one face) that is provably not a 2-coboundary, so H2 nontriviality is satisfiable as well. Sanity lemmas confirm the opposite pole: singleton covers have trivial H1 and the empty cover trivial H2. Everything here is sorry-free and axiom-free; the module deliberately avoids Mathlib's abelian-category Čech theory because ProofKind is not a group — only its reassignments are.
-/

/- PLAIN
Imagine several district maps of one city, each drawn by a different surveyor who only covers their own district. Where two districts share a street, the maps either agree — and then a single city map can always be stitched together (we prove the stitching always works) — or they disagree, and no city map exists (we exhibit two surveyors who provably cannot be reconciled). The next layer up asks a subtler question: even when every pair of maps can be aligned by a simple relabeling, can all the relabelings be chosen consistently at once? We build a three-district city where they cannot — going around the loop of districts forces a twist that never cancels — and check it in the kernel. One dimension up, we build a four-district city whose districts agree in every trio yet carry a global twist over the whole sphere of overlaps that no re-labeling of pairs can undo.
confidence: 78
breaks: The analogy shows degree 0 and 1 faithfully but hides that our "relabelings" are constant per district-pair rather than varying street-by-street, and degree 2 (the triple-overlap obstruction) has no everyday stitching counterpart in the district-map picture — its nontrivial example (four districts arranged as a hollow tetrahedron whose global twist cannot be undone) is checked in the kernel but the map analogy genuinely runs out there.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="16" r="7" stroke="var(--green)"/>
  <circle cx="22" cy="52" r="7" stroke="var(--green)"/>
  <circle cx="58" cy="52" r="7" stroke="var(--green)"/>
  <line x1="35" y1="22" x2="27" y2="46" stroke="var(--text2)"/>
  <line x1="45" y1="22" x2="53" y2="46" stroke="var(--text2)"/>
  <line x1="29" y1="54" x2="51" y2="54" stroke="var(--text2)"/>
  <path d="M36 34 L42 40 M42 34 L36 40" stroke="var(--red)" stroke-width="2"/>
  <circle cx="40" cy="42" r="26" stroke="var(--amber)" stroke-dasharray="3 4"/>
</svg>
-/

import Mathlib.Logic.Relation
import Mathlib.Algebra.Group.End
import PhysProof.Foundations.Awareness.Core

/-!
# PhysProof.CategoryTheory.CechSetCohomology

**Set-level Čech cohomology over the principal down-set cover of an
import graph.** This is the module that four sessions of postmortems
named as the shared blocker behind the three `SheafOfSorries`
axiom-schemas (`H0_global_sections_axiom`, `H1_cech_blocked_axiom`,
`H2_cech_cornucopia_axiom`, session 306): those axioms could never be
inhabited *as typed* because they were opaque `Prop`-valued constants
(s647 audit). This module supplies the *definitional* content, so the
schemas can be replaced by real `Prop`s.

## Design

The "space" is a vertex type `V` with a directed edge relation
`imp : V → V → Prop` (intended reading: Lean modules and direct
imports). Each cover index `m` in a list `M : List V` contributes the
**principal down-set** `{v | MemDown imp m v}` — everything `m`
transitively reaches (`Relation.ReflTransGen`). Matching
`SheafOfSorries.ImportLE G v m = ReflTransGen G.imports m v`, we have
`MemDown G.imports m v ↔ ImportLE G v m` definitionally.

- **Degree 0** — the presheaf of `A`-valued sections on down-sets.
  `LocalFamily`, `IsCompatible`, `GluesTo`, `IsGlobalSection`, and the
  genuine (choice-based) gluing theorem `gluingProperty_holds`: every
  compatible family glues. Flip side (`PairWitness`): independently
  assigned local data on a two-module graph provably cannot glue.
- **Degrees 1, 2** — constant-per-overlap cochains on the nerve of the
  cover, valued in an arbitrary coefficient group `Γ` (intended
  reading: `Equiv.Perm ProofKind`, honest-count bucket reassignments).
  A single normalization-free cocycle clause (the degenerate instances
  `i = j = k` force `g i i = 1` automatically), coboundaries,
  `H1Nontrivial`, `H2Nontrivial`.
- **Non-vacuity payload** (`TriangleWitness`): a 6-vertex graph whose
  three down-sets pairwise overlap with empty triple intersection —
  the nerve is a hollow triangle — carries a kernel-checked 1-cocycle
  (the `genuine ↔ specified` swap on one edge) that is **not** a
  coboundary.

## Honesty notes

- These are cochains with **one group element per (pair of) cover
  indices**, i.e. simplicial cochains on the nerve with constant
  coefficients — the correct first quotient of full Čech theory for a
  constant coefficient system, and all that the `SheafOfSorries`
  promotion needs. Overlap-varying coefficient sheaves are future work.
- For **nonabelian** `Γ` the degree-2 cocycle identity below is a fixed
  composition-order convention (nonabelian H² is delicate); the
  degree-1 layer, where the witness lives, is standard nonabelian Čech.
- `isGlobalSection_of_fun` proves every *bona fide* global function is
  a global section — the set-level presheaf of functions is flasque.
  That triviality is stated as a theorem precisely so nobody mistakes
  it for content: the content at degree 0 is (a) the gluing theorem
  for arbitrary compatible families and (b) the `PairWitness` failure.
-/

namespace PhysProof.CategoryTheory.CechSet

open PhysProof.Awareness

-- ─────────────────────────────────────────────────────────────────
-- The site: principal down-sets of a directed graph
-- ─────────────────────────────────────────────────────────────────

variable {V : Type*} {A : Type*}

/-- `v` lies in the **principal down-set** of `m`: the vertex `m`
    reaches `v` through zero or more edges of `imp`. For a module
    graph this is "`m` transitively imports `v` (or is `v`)". This is
    definitionally `SheafOfSorries.ImportLE G v m` when
    `imp := G.imports`. -/
def MemDown (imp : V → V → Prop) (m v : V) : Prop :=
  Relation.ReflTransGen imp m v

/-- Every vertex lies in its own principal down-set (reflexivity of
    reachability); hence each cover element is nonempty. -/
theorem memDown_self (imp : V → V → Prop) (m : V) : MemDown imp m m :=
  Relation.ReflTransGen.refl

/-- A direct edge witnesses down-set membership. -/
theorem memDown_of_imports (imp : V → V → Prop) {m v : V} (h : imp m v) :
    MemDown imp m v :=
  Relation.ReflTransGen.single h

/-- Two principal down-sets **overlap** when some vertex lies in both.
    Overlaps are the 1-simplices of the nerve of the down-set cover. -/
def Overlaps (imp : V → V → Prop) (i j : V) : Prop :=
  ∃ v, MemDown imp i v ∧ MemDown imp j v

/-- Every down-set overlaps itself (at its own apex). -/
theorem overlaps_self (imp : V → V → Prop) (i : V) : Overlaps imp i i :=
  ⟨i, memDown_self imp i, memDown_self imp i⟩

-- ─────────────────────────────────────────────────────────────────
-- Degree 0: the presheaf of A-valued sections and the gluing property
-- ─────────────────────────────────────────────────────────────────

/-- A **family of local sections**: for each cover index `m`, an
    `A`-valued assignment on the principal down-set of `m` (the value
    may depend on the index `m`, which is what makes incompatibility
    possible). Intended reading: per-sub-DAG classifier outputs. -/
def LocalFamily (imp : V → V → Prop) (A : Type*) : Type _ :=
  ∀ m v : V, MemDown imp m v → A

/-- The family of restrictions of one global assignment `c : V → A`
    to every down-set. -/
def restrictFamily (imp : V → V → Prop) (c : V → A) : LocalFamily imp A :=
  fun _ v _ => c v

/-- **Compatibility on overlaps**: any two members of the family agree
    at every vertex their down-sets share. This is the Čech degree-0
    cocycle condition for a presheaf of sets. -/
def IsCompatible (imp : V → V → Prop) (M : List V)
    (fam : LocalFamily imp A) : Prop :=
  ∀ i ∈ M, ∀ j ∈ M, ∀ v : V, ∀ (hi : MemDown imp i v) (hj : MemDown imp j v),
    fam i v hi = fam j v hj

/-- A global assignment `c` **glues** the family `fam` when `c` agrees
    with `fam m` on the down-set of every cover index `m`. -/
def GluesTo (imp : V → V → Prop) (M : List V)
    (fam : LocalFamily imp A) (c : V → A) : Prop :=
  ∀ m ∈ M, ∀ v : V, ∀ (h : MemDown imp m v), c v = fam m v h

/-- `c : V → A` is a **global section** of the down-set cover: its
    restrictions to the cover elements agree on all overlaps.
    (Paper §6, Proposition 6.1's phrase "bucket decisions that do not
    depend on which sub-DAG we restrict to".) -/
def IsGlobalSection (imp : V → V → Prop) (M : List V) (c : V → A) : Prop :=
  IsCompatible imp M (restrictFamily imp c)

/-- Restrictions of a single global assignment are automatically
    compatible — the set-level presheaf of functions is flasque. This
    is deliberately stated as a (trivial) theorem so the triviality is
    visible: the degree-0 *content* lives in `gluingProperty_holds`
    and in the `PairWitness` failure below, not here. -/
theorem isGlobalSection_of_fun (imp : V → V → Prop) (M : List V) (c : V → A) :
    IsGlobalSection imp M c := by
  intro _ _ _ _ _ _ _
  rfl

/-- In particular a **constant classifier is a global section** — the
    first non-vacuity witness requested for the SheafOfSorries
    promotion. -/
theorem constant_isGlobalSection (imp : V → V → Prop) (M : List V) (a : A) :
    IsGlobalSection imp M (fun _ => a) :=
  isGlobalSection_of_fun imp M _

/-- Any family that some global assignment glues is compatible —
    gluability implies overlap-agreement (the easy direction of the
    sheaf condition). -/
theorem isCompatible_of_gluesTo (imp : V → V → Prop) (M : List V)
    (fam : LocalFamily imp A) (c : V → A) (h : GluesTo imp M fam c) :
    IsCompatible imp M fam := by
  intro i hi j hj v hvi hvj
  rw [← h i hi v hvi, ← h j hj v hvj]

/-- The **degree-0 gluing property** of the down-set cover for
    `A`-valued sections: every compatible family of local sections
    extends to a global assignment. -/
def GluingProperty (imp : V → V → Prop) (M : List V) (A : Type*) : Prop :=
  ∀ fam : LocalFamily imp A, IsCompatible imp M fam →
    ∃ c : V → A, GluesTo imp M fam c

/-- **The set-level sheaf condition holds** (hard direction of H⁰):
    every compatible family glues. The construction is genuinely
    choice-based — at each covered vertex pick any covering index and
    read the value off; compatibility makes the choice immaterial.
    Off the covered region the default value is used. -/
theorem gluingProperty_holds (imp : V → V → Prop) (M : List V)
    (A : Type*) [Inhabited A] : GluingProperty imp M A := by
  intro fam hcomp
  classical
  refine ⟨fun v =>
    if h : ∃ m, m ∈ M ∧ MemDown imp m v
    then fam h.choose v h.choose_spec.2 else default, ?_⟩
  intro m hm v hv
  have hex : ∃ m', m' ∈ M ∧ MemDown imp m' v := ⟨m, hm, hv⟩
  exact (dif_pos hex).trans
    (hcomp _ hex.choose_spec.1 _ hm v hex.choose_spec.2 hv)

/-- Gluings are **unique on the covered region**: two global
    assignments gluing the same family agree at every vertex some
    cover element reaches. (Off the cover nothing constrains them —
    that is the honest reason uniqueness is local.) -/
theorem gluesTo_unique_on_cover (imp : V → V → Prop) (M : List V)
    (fam : LocalFamily imp A) {c₁ c₂ : V → A}
    (h₁ : GluesTo imp M fam c₁) (h₂ : GluesTo imp M fam c₂) :
    ∀ v : V, (∃ m, m ∈ M ∧ MemDown imp m v) → c₁ v = c₂ v := by
  rintro v ⟨m, hm, hv⟩
  rw [h₁ m hm v hv, h₂ m hm v hv]

-- ─────────────────────────────────────────────────────────────────
-- Degrees 1 and 2: nerve cochains with coefficients in a group
-- ─────────────────────────────────────────────────────────────────

section Cochains

variable {Γ : Type*} [Group Γ]

/-- A **1-cochain** on the nerve: one coefficient-group element per
    ordered pair of cover indices (a "reassignment" attached to each
    potential overlap; values on non-overlapping pairs are inert
    because every condition below is gated on an overlap witness). -/
def OneCochain (V : Type*) (Γ : Type*) : Type _ := V → V → Γ

/-- The **1-cocycle condition**: on every triple of cover indices
    whose down-sets share a vertex, `g i k = g i j * g j k`. The
    degenerate instances are absorbed: taking `i = j = k` (the triple
    overlap is the down-set itself, nonempty at the apex) forces
    `g i i = 1`, and `(i, j, i)` then forces `g j i = (g i j)⁻¹` on
    overlapping pairs — no separate normalization clauses needed. -/
def IsOneCocycle (imp : V → V → Prop) (M : List V) (g : OneCochain V Γ) : Prop :=
  ∀ i ∈ M, ∀ j ∈ M, ∀ k ∈ M,
    (∃ v, MemDown imp i v ∧ MemDown imp j v ∧ MemDown imp k v) →
      g i k = g i j * g j k

/-- The coboundary of a 0-cochain `h : V → Γ` (one reassignment per
    cover index): `(δh) i j = h i * (h j)⁻¹`. -/
def coboundaryOfZero (h : V → Γ) : OneCochain V Γ :=
  fun i j => h i * (h j)⁻¹

/-- `g` is a **1-coboundary**: some 0-cochain `h` produces it on every
    overlapping pair of cover indices. -/
def IsOneCoboundary (imp : V → V → Prop) (M : List V) (g : OneCochain V Γ) : Prop :=
  ∃ h : V → Γ, ∀ i ∈ M, ∀ j ∈ M, Overlaps imp i j → g i j = h i * (h j)⁻¹

/-- δ² = 0 at this level: coboundaries of 0-cochains are 1-cocycles. -/
theorem coboundaryOfZero_isOneCocycle (imp : V → V → Prop) (M : List V)
    (h : V → Γ) : IsOneCocycle imp M (coboundaryOfZero h) := by
  intro i _ j _ k _ _
  simp only [coboundaryOfZero]
  rw [mul_assoc, inv_mul_cancel_left]

/-- Coboundaries are coboundaries (registration lemma; the witness is
    the producing 0-cochain itself). -/
theorem coboundaryOfZero_isOneCoboundary (imp : V → V → Prop) (M : List V)
    (h : V → Γ) : IsOneCoboundary imp M (coboundaryOfZero h) :=
  ⟨h, fun _ _ _ _ _ => rfl⟩

/-- **Ĥ¹ of the down-set cover is nontrivial** (set-level): some
    1-cocycle is not a coboundary. This is the definitional Prop that
    `SheafOfSorries.H1CechBlocked` delegates to. -/
def H1Nontrivial (imp : V → V → Prop) (M : List V)
    (Γ : Type*) [Group Γ] : Prop :=
  ∃ g : OneCochain V Γ, IsOneCocycle imp M g ∧ ¬ IsOneCoboundary imp M g

/-- Sanity pole: a **singleton cover has trivial Ĥ¹** — every cocycle
    on one down-set is a coboundary. Together with the
    `TriangleWitness` below this shows `H1Nontrivial` genuinely
    depends on the graph: it is neither always false nor always true. -/
theorem h1_trivial_singleton (imp : V → V → Prop) (m : V)
    (Γ : Type*) [Group Γ] : ¬ H1Nontrivial imp [m] Γ := by
  rintro ⟨g, hg, hnb⟩
  have hmm : g m m = 1 := by
    have h := hg m (by simp) m (by simp) m (by simp)
      ⟨m, memDown_self imp m, memDown_self imp m, memDown_self imp m⟩
    exact left_eq_mul.mp h
  refine hnb ⟨fun _ => 1, ?_⟩
  intro i hi j hj _
  simp only [List.mem_singleton] at hi hj
  subst hi; subst hj
  simp [hmm]

/-- A **2-cochain** on the nerve: one coefficient per ordered triple
    of cover indices (attached to potential triple overlaps). -/
def TwoCochain (V : Type*) (Γ : Type*) : Type _ := V → V → V → Γ

/-- The **2-cocycle condition** on quadruple overlaps, written
    multiplicatively in the fixed order
    `w j k l * (w i k l)⁻¹ * w i j l * (w i j k)⁻¹ = 1`. For abelian
    `Γ` this is the standard simplicial identity; for nonabelian `Γ`
    it is one fixed composition-order convention (nonabelian H² is
    delicate — see the module header honesty notes). -/
def IsTwoCocycle (imp : V → V → Prop) (M : List V) (w : TwoCochain V Γ) : Prop :=
  ∀ i ∈ M, ∀ j ∈ M, ∀ k ∈ M, ∀ l ∈ M,
    (∃ v, MemDown imp i v ∧ MemDown imp j v ∧ MemDown imp k v ∧ MemDown imp l v) →
      w j k l * (w i k l)⁻¹ * w i j l * (w i j k)⁻¹ = 1

/-- The coboundary of a 1-cochain:
    `(δg) i j k = g i j * g j k * (g i k)⁻¹` — the failure of `g` to
    satisfy the 1-cocycle identity on the triple `(i, j, k)`. -/
def coboundaryOfOne (g : OneCochain V Γ) : TwoCochain V Γ :=
  fun i j k => g i j * g j k * (g i k)⁻¹

/-- `w` is a **2-coboundary**: some 1-cochain produces it on every
    triple-overlapping triple of cover indices. -/
def IsTwoCoboundary (imp : V → V → Prop) (M : List V) (w : TwoCochain V Γ) : Prop :=
  ∃ g : OneCochain V Γ, ∀ i ∈ M, ∀ j ∈ M, ∀ k ∈ M,
    (∃ v, MemDown imp i v ∧ MemDown imp j v ∧ MemDown imp k v) →
      w i j k = g i j * g j k * (g i k)⁻¹

/-- **Ĥ² of the down-set cover is nontrivial** (set-level): some
    2-cocycle is not a 2-coboundary. This is the definitional Prop
    that `SheafOfSorries.H2CechCornucopia` delegates to. -/
def H2Nontrivial (imp : V → V → Prop) (M : List V)
    (Γ : Type*) [Group Γ] : Prop :=
  ∃ w : TwoCochain V Γ, IsTwoCocycle imp M w ∧ ¬ IsTwoCoboundary imp M w

/-- Sanity pole: the **empty cover has trivial Ĥ²** (every 2-cochain
    is vacuously a coboundary of the constant-1 1-cochain). Used by
    the SheafOfSorries `H2_cech_cornucopia_satisfiable` degenerate
    instance. -/
theorem h2_trivial_nil (imp : V → V → Prop) (Γ : Type*) [Group Γ] :
    ¬ H2Nontrivial imp ([] : List V) Γ := by
  rintro ⟨w, -, hnb⟩
  refine hnb ⟨fun _ _ => 1, ?_⟩
  intro i hi
  simp at hi

/-- Sanity pole (degree 1): the empty cover has trivial Ĥ¹ as well. -/
theorem h1_trivial_nil (imp : V → V → Prop) (Γ : Type*) [Group Γ] :
    ¬ H1Nontrivial imp ([] : List V) Γ := by
  rintro ⟨g, -, hnb⟩
  refine hnb ⟨fun _ => 1, ?_⟩
  intro i hi
  simp at hi

end Cochains

-- ─────────────────────────────────────────────────────────────────
-- Non-vacuity witness 1 (degree 0 failure): independently assigned
-- local data on a two-module graph that provably cannot glue
-- ─────────────────────────────────────────────────────────────────

namespace PairWitness

/-- Two top modules `x1`, `x2` both directly importing one shared
    module `w` — the minimal overlap situation. -/
def edges2 : String → String → Prop := fun x y =>
  (x = "x1" ∧ y = "w") ∨ (x = "x2" ∧ y = "w")

/-- The two cover indices. -/
def tops2 : List String := ["x1", "x2"]

/-- Independently assigned local classifier data: the `x1` surveyor
    grades the shared theorem `.genuine`, the `x2` surveyor grades the
    same theorem `.specified`. This is the shape of the session-270
    "51 phantom edges" incident: a per-sub-DAG assignment that
    disagrees with itself on an overlap. -/
def phantomFamily : LocalFamily edges2 (List (String × ProofKind)) :=
  fun m _ _ =>
    if m = "x1" then [("phantom_edge_thm", ProofKind.genuine)]
    else [("phantom_edge_thm", ProofKind.specified)]

/-- `x1` reaches the shared module `w`. -/
theorem memDown_x1_w : MemDown edges2 "x1" "w" :=
  memDown_of_imports _ (Or.inl ⟨rfl, rfl⟩)

/-- `x2` reaches the shared module `w`. -/
theorem memDown_x2_w : MemDown edges2 "x2" "w" :=
  memDown_of_imports _ (Or.inr ⟨rfl, rfl⟩)

/-- **The disagreeing family is not compatible** — the second
    non-vacuity witness requested for the SheafOfSorries promotion:
    a concrete two-module DAG whose independently assigned
    restrictions do NOT form a global section. -/
theorem phantomFamily_not_compatible :
    ¬ IsCompatible edges2 tops2 phantomFamily := by
  intro h
  have hw := h "x1" (by simp [tops2]) "x2" (by simp [tops2]) "w"
    memDown_x1_w memDown_x2_w
  simp [phantomFamily] at hw

/-- Consequently **no global classifier glues the disagreeing
    family** — gluability would imply compatibility. -/
theorem phantomFamily_not_gluable :
    ¬ ∃ c : String → List (String × ProofKind),
        GluesTo edges2 tops2 phantomFamily c := by
  rintro ⟨c, hc⟩
  exact phantomFamily_not_compatible
    (isCompatible_of_gluesTo edges2 tops2 phantomFamily c hc)

end PairWitness

-- ─────────────────────────────────────────────────────────────────
-- Non-vacuity witness 2 (degree 1): a hollow-triangle nerve carrying
-- a 1-cocycle that is not a coboundary
-- ─────────────────────────────────────────────────────────────────

namespace TriangleWitness

/-- Six-vertex module graph: three top modules `a`, `b`, `c` and three
    shared leaves `p`, `q`, `r`, with `a, b → p`, `b, c → q`,
    `c, a → r`. The three principal down-sets `{a,p,r}`, `{b,p,q}`,
    `{c,q,r}` pairwise overlap (at `p`, `q`, `r` respectively) but
    have **empty triple intersection** — the nerve of the cover is a
    hollow triangle, the minimal closed loop no 2-simplex fills. -/
def edges : String → String → Prop := fun x y =>
  (x = "a" ∧ y = "p") ∨ (x = "b" ∧ y = "p") ∨ (x = "b" ∧ y = "q") ∨
  (x = "c" ∧ y = "q") ∨ (x = "c" ∧ y = "r") ∨ (x = "a" ∧ y = "r")

/-- The three cover indices (top modules). -/
def tops : List String := ["a", "b", "c"]

/-- No self-imports — the acyclicity field a `ModuleDAG` built on
    `edges` needs. -/
theorem edges_irrefl : ∀ m : String, ¬ edges m m := by
  intro m h
  rcases h with ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ <;>
    simp at h

/-- Reachability characterization: the down-set of `a` is `{a, p, r}`. -/
theorem memDown_a {v : String} (h : MemDown edges "a" v) :
    v = "a" ∨ v = "p" ∨ v = "r" := by
  have h' : Relation.ReflTransGen edges "a" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl
    · rcases e with ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩
      · exact Or.inr (Or.inl rfl)
      · simp at he
      · simp at he
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr rfl)
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;>
        simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;>
        simp at he

/-- Reachability characterization: the down-set of `b` is `{b, p, q}`. -/
theorem memDown_b {v : String} (h : MemDown edges "b" v) :
    v = "b" ∨ v = "p" ∨ v = "q" := by
  have h' : Relation.ReflTransGen edges "b" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl
    · rcases e with ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩
      · simp at he
      · exact Or.inr (Or.inl rfl)
      · exact Or.inr (Or.inr rfl)
      · simp at he
      · simp at he
      · simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;>
        simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;>
        simp at he

/-- Reachability characterization: the down-set of `c` is `{c, q, r}`. -/
theorem memDown_c {v : String} (h : MemDown edges "c" v) :
    v = "c" ∨ v = "q" ∨ v = "r" := by
  have h' : Relation.ReflTransGen edges "c" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨-, rfl⟩ | ⟨he, -⟩
      · simp at he
      · simp at he
      · simp at he
      · exact Or.inr (Or.inl rfl)
      · exact Or.inr (Or.inr rfl)
      · simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;>
        simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;>
        simp at he

/-- **Empty triple intersection**: no vertex lies in all three
    down-sets — the hollow interior of the triangle. -/
theorem no_common_abc (v : String) (ha : MemDown edges "a" v)
    (hb : MemDown edges "b" v) (hc : MemDown edges "c" v) : False := by
  rcases memDown_a ha with rfl | rfl | rfl
  · rcases memDown_b hb with h | h | h <;> simp at h
  · rcases memDown_c hc with h | h | h <;> simp at h
  · rcases memDown_b hb with h | h | h <;> simp at h

/-- `a` reaches the shared leaf `p`. -/
theorem memDown_a_p : MemDown edges "a" "p" :=
  memDown_of_imports _ (Or.inl ⟨rfl, rfl⟩)

/-- `b` reaches the shared leaf `p`. -/
theorem memDown_b_p : MemDown edges "b" "p" :=
  memDown_of_imports _ (Or.inr (Or.inl ⟨rfl, rfl⟩))

/-- `b` reaches the shared leaf `q`. -/
theorem memDown_b_q : MemDown edges "b" "q" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩)))

/-- `c` reaches the shared leaf `q`. -/
theorem memDown_c_q : MemDown edges "c" "q" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))))

/-- `c` reaches the shared leaf `r`. -/
theorem memDown_c_r : MemDown edges "c" "r" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩)))))

/-- `a` reaches the shared leaf `r`. -/
theorem memDown_a_r : MemDown edges "a" "r" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨rfl, rfl⟩)))))

/-- The bucket reassignment carried around the loop: the
    `genuine ↔ specified` swap — evocatively, the transition that
    turns a genuine proof into a conditional-form (Blocked) one. -/
def sigma : Equiv.Perm ProofKind :=
  Equiv.swap ProofKind.genuine ProofKind.specified

/-- The swap is a genuinely nontrivial reassignment. -/
theorem sigma_ne_one : sigma ≠ 1 := by
  intro h
  have h2 : ProofKind.genuine = ProofKind.specified :=
    Equiv.swap_eq_one_iff.mp h
  exact absurd h2 (by decide)

/-- The witness 1-cochain: the swap `sigma` on the (unordered) edge
    `{a, b}` of the nerve, identity elsewhere. -/
def gW : String → String → Equiv.Perm ProofKind := fun i j =>
  if (i = "a" ∧ j = "b") ∨ (i = "b" ∧ j = "a") then sigma else 1

set_option linter.unusedSimpArgs false in
/-- **`gW` is a 1-cocycle.** The cocycle condition is only ever tested
    on triples whose down-sets share a vertex; the only genuinely
    3-element triple `{a, b, c}` has empty common intersection
    (`no_common_abc`), and every degenerate triple check reduces to
    `sigma * sigma = 1` (the swap is an involution) or to trivial
    group identities. -/
theorem gW_isOneCocycle : IsOneCocycle edges tops gW := by
  intro i hi j hj k hk hov
  simp only [tops, List.mem_cons, List.mem_singleton, List.not_mem_nil,
    or_false] at hi hj hk
  rcases hi with rfl | rfl | rfl <;> rcases hj with rfl | rfl | rfl <;>
    rcases hk with rfl | rfl | rfl <;>
    first
      | (obtain ⟨v, h1, h2, h3⟩ := hov
         exact (no_common_abc v (by assumption) (by assumption)
           (by assumption)).elim)
      | simp [gW, sigma, Equiv.swap_mul_self]

/-- **`gW` is not a coboundary.** Any 0-cochain `h` producing it would
    satisfy `h b = h c` (edge `{b,c}` carries `1`), `h a = h c` (edge
    `{a,c}` carries `1`), hence `h a = h b` — but then the edge
    `{a,b}` would carry `h a * (h b)⁻¹ = 1`, not the swap. The loop
    around the hollow triangle cannot be untwisted. -/
theorem gW_not_isOneCoboundary : ¬ IsOneCoboundary edges tops gW := by
  rintro ⟨h, hh⟩
  have hab := hh "a" (by simp [tops]) "b" (by simp [tops])
    ⟨"p", memDown_a_p, memDown_b_p⟩
  have hbc := hh "b" (by simp [tops]) "c" (by simp [tops])
    ⟨"q", memDown_b_q, memDown_c_q⟩
  have hac := hh "a" (by simp [tops]) "c" (by simp [tops])
    ⟨"r", memDown_a_r, memDown_c_r⟩
  rw [show gW "a" "b" = sigma by simp [gW]] at hab
  rw [show gW "b" "c" = 1 by simp [gW]] at hbc
  rw [show gW "a" "c" = 1 by simp [gW]] at hac
  have hbc' : h "b" = h "c" := mul_inv_eq_one.mp hbc.symm
  have hac' : h "a" = h "c" := mul_inv_eq_one.mp hac.symm
  have hσ : sigma = 1 := by
    rw [hab, hac', ← hbc']
    simp
  exact sigma_ne_one hσ

/-- **Ĥ¹ nontriviality is satisfiable** — the honesty payload: the
    hollow-triangle down-set cover carries a kernel-checked 1-cocycle
    that is not a coboundary, with coefficients in honest-count bucket
    reassignments. This is the witness the SheafOfSorries promotion
    (session 711) uses to prove the restated
    `H1_cech_blocked_unconditional`. -/
theorem h1Nontrivial_triangle :
    H1Nontrivial edges tops (Equiv.Perm ProofKind) :=
  ⟨gW, gW_isOneCocycle, gW_not_isOneCoboundary⟩

end TriangleWitness

-- ─────────────────────────────────────────────────────────────────
-- Non-vacuity witness 3 (degree 2): a hollow-tetrahedron nerve
-- carrying a 2-cocycle that is not a 2-coboundary
-- ─────────────────────────────────────────────────────────────────

namespace TetrahedronWitness

/-- Eight-vertex module graph: four top modules `a, b, c, d` and four
    shared leaves, one per 3-element subset of the tops —
    `p` (imported by `a, b, c`), `q` (by `a, b, d`), `r` (by
    `a, c, d`), `s` (by `b, c, d`). The four principal down-sets
    `{a,p,q,r}`, `{b,p,q,s}`, `{c,p,r,s}`, `{d,q,r,s}` meet in every
    **triple** (at the subset's leaf) while the **quadruple**
    intersection is empty — the nerve of the cover is the boundary of
    the 3-simplex, a hollow tetrahedron (an S²): all four 2-faces
    present, no 3-simplex to fill them. -/
def edges : String → String → Prop := fun x y =>
  (x = "a" ∧ y = "p") ∨ (x = "b" ∧ y = "p") ∨ (x = "c" ∧ y = "p") ∨
  (x = "a" ∧ y = "q") ∨ (x = "b" ∧ y = "q") ∨ (x = "d" ∧ y = "q") ∨
  (x = "a" ∧ y = "r") ∨ (x = "c" ∧ y = "r") ∨ (x = "d" ∧ y = "r") ∨
  (x = "b" ∧ y = "s") ∨ (x = "c" ∧ y = "s") ∨ (x = "d" ∧ y = "s")

/-- The four cover indices (top modules). -/
def tops : List String := ["a", "b", "c", "d"]

/-- No self-imports — the acyclicity field a `ModuleDAG` built on
    `edges` needs. -/
theorem edges_irrefl : ∀ m : String, ¬ edges m m := by
  intro m h
  rcases h with ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ |
    ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩ <;> simp at h

/-- Reachability characterization: the down-set of `a` is
    `{a, p, q, r}`. -/
theorem memDown_a {v : String} (h : MemDown edges "a" v) :
    v = "a" ∨ v = "p" ∨ v = "q" ∨ v = "r" := by
  have h' : Relation.ReflTransGen edges "a" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl | rfl
    · rcases e with ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩
      · exact Or.inr (Or.inl rfl)
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inl rfl))
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inr rfl))
      · simp at he
      · simp at he
      · simp at he
      · simp at he
      · simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he

/-- Reachability characterization: the down-set of `b` is
    `{b, p, q, s}`. -/
theorem memDown_b {v : String} (h : MemDown edges "b" v) :
    v = "b" ∨ v = "p" ∨ v = "q" ∨ v = "s" := by
  have h' : Relation.ReflTransGen edges "b" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl | rfl
    · rcases e with ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩
      · simp at he
      · exact Or.inr (Or.inl rfl)
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inl rfl))
      · simp at he
      · simp at he
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inr rfl))
      · simp at he
      · simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he

/-- Reachability characterization: the down-set of `c` is
    `{c, p, r, s}`. -/
theorem memDown_c {v : String} (h : MemDown edges "c" v) :
    v = "c" ∨ v = "p" ∨ v = "r" ∨ v = "s" := by
  have h' : Relation.ReflTransGen edges "c" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl | rfl
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩
      · simp at he
      · simp at he
      · exact Or.inr (Or.inl rfl)
      · simp at he
      · simp at he
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inl rfl))
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inr rfl))
      · simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he

/-- Reachability characterization: the down-set of `d` is
    `{d, q, r, s}`. -/
theorem memDown_d {v : String} (h : MemDown edges "d" v) :
    v = "d" ∨ v = "q" ∨ v = "r" ∨ v = "s" := by
  have h' : Relation.ReflTransGen edges "d" v := h
  clear h
  induction h' with
  | refl => exact Or.inl rfl
  | tail _ e ih =>
    rcases ih with rfl | rfl | rfl | rfl
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨-, rfl⟩
      · simp at he
      · simp at he
      · simp at he
      · simp at he
      · simp at he
      · exact Or.inr (Or.inl rfl)
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inl rfl))
      · simp at he
      · simp at he
      · exact Or.inr (Or.inr (Or.inr rfl))
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he
    · rcases e with ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ |
        ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ | ⟨he, -⟩ <;> simp at he

/-- **Empty quadruple intersection**: no vertex lies in all four
    down-sets — the hollow interior of the tetrahedron. Each leaf is
    shared by exactly three tops; each top only by itself. -/
theorem no_common_abcd (v : String) (ha : MemDown edges "a" v)
    (hb : MemDown edges "b" v) (hc : MemDown edges "c" v)
    (hd : MemDown edges "d" v) : False := by
  rcases memDown_a ha with rfl | rfl | rfl | rfl
  · rcases memDown_b hb with h | h | h | h <;> simp at h
  · rcases memDown_d hd with h | h | h | h <;> simp at h
  · rcases memDown_c hc with h | h | h | h <;> simp at h
  · rcases memDown_b hb with h | h | h | h <;> simp at h

/-- `a` reaches the `{a,b,c}` leaf `p`. -/
theorem memDown_a_p : MemDown edges "a" "p" :=
  memDown_of_imports _ (Or.inl ⟨rfl, rfl⟩)

/-- `b` reaches the `{a,b,c}` leaf `p`. -/
theorem memDown_b_p : MemDown edges "b" "p" :=
  memDown_of_imports _ (Or.inr (Or.inl ⟨rfl, rfl⟩))

/-- `c` reaches the `{a,b,c}` leaf `p`. -/
theorem memDown_c_p : MemDown edges "c" "p" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩)))

/-- `a` reaches the `{a,b,d}` leaf `q`. -/
theorem memDown_a_q : MemDown edges "a" "q" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))))

/-- `b` reaches the `{a,b,d}` leaf `q`. -/
theorem memDown_b_q : MemDown edges "b" "q" :=
  memDown_of_imports _ (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩)))))

/-- `d` reaches the `{a,b,d}` leaf `q`. -/
theorem memDown_d_q : MemDown edges "d" "q" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))))))

/-- `a` reaches the `{a,c,d}` leaf `r`. -/
theorem memDown_a_r : MemDown edges "a" "r" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩)))))))

/-- `c` reaches the `{a,c,d}` leaf `r`. -/
theorem memDown_c_r : MemDown edges "c" "r" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
      (Or.inl ⟨rfl, rfl⟩))))))))

/-- `d` reaches the `{a,c,d}` leaf `r`. -/
theorem memDown_d_r : MemDown edges "d" "r" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
      (Or.inl ⟨rfl, rfl⟩)))))))))

/-- `b` reaches the `{b,c,d}` leaf `s`. -/
theorem memDown_b_s : MemDown edges "b" "s" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
      (Or.inr (Or.inl ⟨rfl, rfl⟩))))))))))

/-- `c` reaches the `{b,c,d}` leaf `s`. -/
theorem memDown_c_s : MemDown edges "c" "s" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
      (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩)))))))))))

/-- `d` reaches the `{b,c,d}` leaf `s`. -/
theorem memDown_d_s : MemDown edges "d" "s" :=
  memDown_of_imports _
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
      (Or.inr (Or.inr (Or.inr ⟨rfl, rfl⟩)))))))))))

/-- The ordered triple `(i,j,k)` lies on the distinguished 2-face of
    the nerve: its entries are a permutation of `{a, b, c}`. -/
def onFace (i j k : String) : Prop :=
  (i = "a" ∧ j = "b" ∧ k = "c") ∨ (i = "a" ∧ j = "c" ∧ k = "b") ∨
  (i = "b" ∧ j = "a" ∧ k = "c") ∨ (i = "b" ∧ j = "c" ∧ k = "a") ∨
  (i = "c" ∧ j = "a" ∧ k = "b") ∨ (i = "c" ∧ j = "b" ∧ k = "a")

instance (i j k : String) : Decidable (onFace i j k) := by
  unfold onFace; infer_instance

/-- The witness 2-cochain: the `genuine ↔ specified` swap
    (`TriangleWitness.sigma`) on every ordering of the `(a,b,c)`
    face of the nerve, identity on the other three faces and on all
    degenerate triples. -/
def wT : String → String → String → Equiv.Perm ProofKind := fun i j k =>
  if onFace i j k then TriangleWitness.sigma else 1

set_option linter.unusedSimpArgs false in
set_option maxHeartbeats 1600000 in
/-- **`wT` is a 2-cocycle.** The condition is only tested on
    quadruples of cover indices whose down-sets share a vertex. The
    24 orderings of the four DISTINCT tops are vacuous — the
    quadruple intersection is empty (`no_common_abcd`). Every
    remaining quadruple has ≤ 3 distinct entries, and then the four
    face-terms of the identity contain an **even** number of
    `sigma`s (dropping each of the two duplicated positions yields
    the same 3-element subset), so the fixed-order product collapses
    to a power of the involution `sigma² = 1`. -/
theorem wT_isTwoCocycle : IsTwoCocycle edges tops wT := by
  intro i hi j hj k hk l hl hov
  simp only [tops, List.mem_cons, List.mem_singleton, List.not_mem_nil,
    or_false] at hi hj hk hl
  rcases hi with rfl | rfl | rfl | rfl <;> rcases hj with rfl | rfl | rfl | rfl <;>
    rcases hk with rfl | rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;>
    first
      | (obtain ⟨v, h1, h2, h3, h4⟩ := hov
         exact (no_common_abcd v (by assumption) (by assumption)
           (by assumption) (by assumption)).elim)
      | simp [wT, onFace, TriangleWitness.sigma, Equiv.swap_mul_self,
          Equiv.swap_inv]

/-- **`wT` is not a 2-coboundary.** Any 1-cochain `g` producing it on
    the four faces satisfies (writing `g_{xy}` for `g x y`):
    `1 = g_{ab} g_{bd} g_{ad}⁻¹` (face `abd`), so `g_{ab} g_{bd} = g_{ad}`;
    `1 = g_{ac} g_{cd} g_{ad}⁻¹` (face `acd`), so `g_{ac} g_{cd} = g_{ad}`;
    `1 = g_{bc} g_{cd} g_{bd}⁻¹` (face `bcd`), so `g_{bc} g_{cd} = g_{bd}`.
    Chaining: `g_{ab} g_{bc} g_{cd} = g_{ab} g_{bd} = g_{ad} =
    g_{ac} g_{cd}`, and cancelling `g_{cd}` on the right gives
    `g_{ab} g_{bc} = g_{ac}` — but then the `abc` face forces
    `sigma = g_{ab} g_{bc} g_{ac}⁻¹ = 1`, contradicting
    `sigma_ne_one`. The sphere cannot be untwisted. (Every step is
    valid in the nonabelian group `Equiv.Perm ProofKind`.) -/
theorem wT_not_isTwoCoboundary : ¬ IsTwoCoboundary edges tops wT := by
  rintro ⟨g, hg⟩
  have habc := hg "a" (by simp [tops]) "b" (by simp [tops]) "c" (by simp [tops])
    ⟨"p", memDown_a_p, memDown_b_p, memDown_c_p⟩
  have habd := hg "a" (by simp [tops]) "b" (by simp [tops]) "d" (by simp [tops])
    ⟨"q", memDown_a_q, memDown_b_q, memDown_d_q⟩
  have hacd := hg "a" (by simp [tops]) "c" (by simp [tops]) "d" (by simp [tops])
    ⟨"r", memDown_a_r, memDown_c_r, memDown_d_r⟩
  have hbcd := hg "b" (by simp [tops]) "c" (by simp [tops]) "d" (by simp [tops])
    ⟨"s", memDown_b_s, memDown_c_s, memDown_d_s⟩
  rw [show wT "a" "b" "c" = TriangleWitness.sigma by simp [wT, onFace]] at habc
  rw [show wT "a" "b" "d" = 1 by simp [wT, onFace]] at habd
  rw [show wT "a" "c" "d" = 1 by simp [wT, onFace]] at hacd
  rw [show wT "b" "c" "d" = 1 by simp [wT, onFace]] at hbcd
  have habd' : g "a" "b" * g "b" "d" = g "a" "d" :=
    mul_inv_eq_one.mp habd.symm
  have hacd' : g "a" "c" * g "c" "d" = g "a" "d" :=
    mul_inv_eq_one.mp hacd.symm
  have hbcd' : g "b" "c" * g "c" "d" = g "b" "d" :=
    mul_inv_eq_one.mp hbcd.symm
  have hkey : g "a" "b" * g "b" "c" = g "a" "c" := by
    have hchain : g "a" "b" * g "b" "c" * g "c" "d" = g "a" "c" * g "c" "d" := by
      rw [mul_assoc, hbcd', habd', hacd']
    exact mul_right_cancel hchain
  have hσ : TriangleWitness.sigma = 1 := by
    rw [habc, hkey, mul_inv_cancel]
  exact TriangleWitness.sigma_ne_one hσ

/-- **Ĥ² nontriviality is satisfiable** — the degree-2 honesty
    payload: the hollow-tetrahedron down-set cover carries a
    kernel-checked 2-cocycle that is not a 2-coboundary, with
    coefficients in honest-count bucket reassignments. This is the
    witness the SheafOfSorries promotion uses to prove the restated
    `H2_cech_cornucopia_unconditional` (scoped s711, built s713). -/
theorem h2Nontrivial_tetrahedron :
    H2Nontrivial edges tops (Equiv.Perm ProofKind) :=
  ⟨wT, wT_isTwoCocycle, wT_not_isTwoCoboundary⟩

end TetrahedronWitness

-- ─────────────────────────────────────────────────────────────────
-- Inline regression checks
-- ─────────────────────────────────────────────────────────────────

#check @gluingProperty_holds
#check @gluesTo_unique_on_cover
#check @h1_trivial_singleton
#check @PairWitness.phantomFamily_not_gluable
#check @TriangleWitness.h1Nontrivial_triangle
#check @TetrahedronWitness.h2Nontrivial_tetrahedron

-- Every triple of tetrahedron down-sets meets at its subset's leaf …
example : ∃ v, MemDown TetrahedronWitness.edges "a" v ∧
    MemDown TetrahedronWitness.edges "b" v ∧
    MemDown TetrahedronWitness.edges "c" v :=
  ⟨"p", TetrahedronWitness.memDown_a_p, TetrahedronWitness.memDown_b_p,
    TetrahedronWitness.memDown_c_p⟩
example : ∃ v, MemDown TetrahedronWitness.edges "b" v ∧
    MemDown TetrahedronWitness.edges "c" v ∧
    MemDown TetrahedronWitness.edges "d" v :=
  ⟨"s", TetrahedronWitness.memDown_b_s, TetrahedronWitness.memDown_c_s,
    TetrahedronWitness.memDown_d_s⟩

-- … while no vertex lies in all four (the hollow interior).
example : ¬ ∃ v, MemDown TetrahedronWitness.edges "a" v ∧
    MemDown TetrahedronWitness.edges "b" v ∧
    MemDown TetrahedronWitness.edges "c" v ∧
    MemDown TetrahedronWitness.edges "d" v := by
  rintro ⟨v, ha, hb, hc, hd⟩
  exact TetrahedronWitness.no_common_abcd v ha hb hc hd

-- The three down-sets of the triangle witness pairwise overlap.
example : Overlaps TriangleWitness.edges "a" "b" :=
  ⟨"p", TriangleWitness.memDown_a_p, TriangleWitness.memDown_b_p⟩
example : Overlaps TriangleWitness.edges "b" "c" :=
  ⟨"q", TriangleWitness.memDown_b_q, TriangleWitness.memDown_c_q⟩
example : Overlaps TriangleWitness.edges "a" "c" :=
  ⟨"r", TriangleWitness.memDown_a_r, TriangleWitness.memDown_c_r⟩

-- A constant classifier over the triangle graph is a global section.
example :
    IsGlobalSection TriangleWitness.edges TriangleWitness.tops
      (fun _ => [("any_thm", ProofKind.genuine)]) :=
  constant_isGlobalSection _ _ _

-- The swap really is an involution (the degenerate cocycle checks
-- rely on this).
example : TriangleWitness.sigma * TriangleWitness.sigma = 1 :=
  Equiv.swap_mul_self _ _

end PhysProof.CategoryTheory.CechSet
