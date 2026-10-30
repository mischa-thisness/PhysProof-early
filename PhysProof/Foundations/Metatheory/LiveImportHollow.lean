/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

/- @dashboard
id: live_import_hollow
label: Live Import Hollow (Ĥ¹ motif on real data)
phase: 10
difficulty: medium
blocks:
blockedBy: sheaf_of_sorries
domain: metatheory
witness_level: intended
desc: The smallest hollow-triangle motif of the LIVE PhysProof import graph, kernel-checked. An 11-module fragment of the s879 export (.module-import-graph.json, 387 modules, 893 internal edges) — the union of the full down-sets of Analysis.Measure.Cylindrical, Foundations.ConstructorTheory.InformationMedium, and Wheeler.Discreteness — whose three down-sets pairwise overlap (at the Linter, the pure-kernel guard, and Brainfuck) with empty triple intersection. The genuine-to-specified swap 1-cocycle on that nerve is proved to be a cocycle and provably not a coboundary. Answers, at motif level, the question SheafOfSorries left open since s306.
relevance: SheafOfSorries proved the hollow-triangle obstruction on a TOY six-vertex graph (s711) and left "whether the LIVE project import graph has nontrivial Ĥ¹" explicitly open. The s879 computation answered the global question (β₁ over F₂ is 0 — every one of the 3018 hollow triangles bounds through filled chains elsewhere) while confirming the local motif is real. This file moves the kernel-checked layer from invented data to measured data: the smallest live motif, with fragment-internal reasoning provably equal to whole-graph reasoning for these three roots.
diffRationale: Medium. The mathematics mirrors the s711 TriangleWitness proof shape verbatim; the new work is the data-tied encoding (a Fintype vertex type with a decidable edge relation), a full decidability layer for down-set membership (closure lemma + 27 exhibited paths) so that overlaps, the empty triple intersection, and the down-set characterizations are closed by decide, and the honest provenance framing of measured-versus-kernel-checked claims.
ref: .module-import-graph.json (s879, schema module-import-graph-v1); scripts/export-module-import-graph.py; Mischa & Claude, "The In-Verse Elephant, Compiled", §5-§6; Čech (1932)
url: https://physproof.thisness.us
links:
  - The In-Verse Elephant, Compiled (paper) §6 | Papers/in-verse-elephant/index.html#sec6 | paper
  - Abramsky & Brandenburger (2011) arXiv:1101.2026 | https://arxiv.org/abs/1101.2026 | paper
  - Nerve of a cover (Wikipedia) | https://en.wikipedia.org/wiki/Nerve_complex | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-22
---
# The live import hollow — the s711 obstruction motif on measured data

`SheafOfSorries.lean` proved the Ĥ¹ obstruction on an invented six-vertex
graph and said so honestly: "Whether the LIVE project import graph has
nontrivial Ĥ¹ remains open." The s879 computation over the regenerated
`.module-import-graph.json` answered the global question and this file
kernel-checks the local one: the smallest hollow-triangle motif the live
nerve actually contains.

## What this is NOT

1. **Not a kernel-checked statement about the whole 387-module graph.**
   The global answer — β₁ over F₂ = 0, no cone point, 3018 hollow
   triangles all bounding through filled chains — is COMPUTED (s879,
   re-verified at encoding time), not kernel-checked. A full-scale
   certificate (36463 nerve edges, 2447773 filled triangles) is
   infeasible today; only the 11-vertex fragment is in the kernel.
2. **Not a claim about full `Equiv.Perm ProofKind` cohomology of the
   live graph.** The global β₁ computation uses F₂ coefficients — the
   swap subgroup {1, genuine↔specified} — an abelian shadow of the
   nonabelian coefficient group the kernel witness uses. Global
   triviality over F₂ does not decide the full-Perm question.
3. **Not decl-level.** The nerve is over the module-level import graph,
   project-internal edges only (Mathlib/Lean imports excluded by the
   exporter). Declaration-level structure is invisible here.
4. **Not a global obstruction.** A hollow triangle whose swap cocycle is
   not a coboundary OVER ITS OWN THREE-SET COVER is fully consistent
   with globally trivial Ĥ¹: in the full nerve the same loop bounds
   through chains of filled triangles passing outside these three
   down-sets. Local motif and global class are different claims; this
   file proves only the former.
5. **Not immune to staleness.** The encoded edges are a Measurement of
   the tree at s879. If the source tree's imports change, this file can
   go stale silently — regenerate with
   `python3 scripts/export-module-import-graph.py` and re-verify the
   fragment (three BFS down-sets over `edges`) before citing it.
-/

/- NARRATIVE
Since session 306 the sheaf-of-sorries program has carried one deliberately open question: the hollow-triangle obstruction — a loop of overlapping module neighborhoods that no consistent relabeling can untwist — was proved on invented six- and eight-vertex graphs, but nobody knew whether the project's own import graph contains the motif. Session 879 regenerated the module import graph (387 modules, 893 internal edges) and computed the answer at both scales: globally the first Čech cohomology over the swap coefficients is trivial — the boundary rank saturates the full 36086-dimensional cycle space, and no module lies in every down-set — yet the nerve contains 3018 hollow triangles, so the local obstruction motif is genuinely present in the real data. This module kernel-checks the smallest such motif. Three roots — the cylindrical measure layer, constructor-theory's information medium, and Wheeler's discreteness — have transitive-import down-sets that pairwise overlap in exactly one module each (the Linter, the pure-kernel guard, and the Brainfuck formalization: the project's three self-honesty organs) while no module lies under all three. The fragment is the union of the three full down-sets, so every statement proved inside it holds verbatim in the whole graph. On this measured hollow triangle the genuine-to-specified swap cocycle is proved to be a 1-cocycle that is not a 1-coboundary, by exactly the s711 proof; the mathematics is unchanged — only the DAG is now real. The file also amends the record: the openness sentence in SheafOfSorries now points here.
-/

/- PLAIN
The project's map of which chapter depends on which was, until now, only tested for hidden twists on toy maps drawn for the purpose. This file takes the real map, measured from the build itself, and finds the smallest genuine loop in it: three wings of the library — measure theory, constructor theory, and Wheeler's it-from-bit shelf — where each pair shares exactly one book (the style checker, the honesty stamp, and the Brainfuck interpreter) and no book sits in all three. Carrying a relabeling of proof verdicts around that loop provably cannot be made consistent — checked by the proof kernel on the measured data. The city-wide survey (done by computer, not by the kernel) says every such loop in the full map can be untwisted by detouring through other streets; what the kernel now certifies is that the loops themselves are real, not an artifact of invented examples.
confidence: 78
breaks: The map analogy hides three things: the "books" are whole modules, not pages; the twist lives in relabelings of five proof-verdict buckets attached constant-per-pair, not street-by-street; and the global no-overall-twist statement is a computed survey over simplified (two-element) coefficients, while the kernel-checked part is only the three-wing loop itself.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="19" r="12" stroke="var(--green)"/>
  <circle cx="25" cy="50" r="12" stroke="var(--green)"/>
  <circle cx="55" cy="50" r="12" stroke="var(--green)"/>
  <circle cx="31.5" cy="33.5" r="2.2" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="48.5" cy="33.5" r="2.2" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="40" cy="51" r="2.2" fill="var(--amber)" stroke="var(--amber)"/>
  <path d="M37 37 L43 43 M43 37 L37 43" stroke="var(--red)" stroke-width="2"/>
</svg>
-/

import PhysProof.Foundations.Metatheory.SheafOfSorries
import Mathlib.Tactic.DeriveFintype
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# PhysProof.Foundations.Metatheory.LiveImportHollow

**The smallest hollow-triangle motif of the LIVE import graph,
kernel-checked.** `SheafOfSorries.lean` (s711) proved the Ĥ¹
obstruction on the invented `TriangleWitness` graph and recorded the
live-graph question as open. This file closes the *local* half of that
question on measured data and records the *global* half as computed.

## Provenance (Measurement-style data-tying)

Every edge below is transcribed from `.module-import-graph.json`
(schema `module-import-graph-v1`, regenerated s879 by
`scripts/export-module-import-graph.py`; 387 modules, 893
project-internal edges; generated 2026-08-22T02:52Z). The 11-vertex
fragment is the **union of the full down-sets of the three roots**

| short          | full module name                                        |
|----------------|---------------------------------------------------------|
| `cylindrical`  | `PhysProof.Analysis.Measure.Cylindrical`                |
| `infoMedium`   | `PhysProof.Foundations.ConstructorTheory.InformationMedium` |
| `discreteness` | `PhysProof.Wheeler.Discreteness`                        |

and a union of down-sets is import-closed, so the fragment contains
every live edge out of every fragment vertex (all 13 of them, checked
at encoding time against the JSON). **Fragment-internal reasoning
therefore equals whole-graph reasoning for these three roots**: their
down-sets, overlaps, and triple intersection computed here are their
live values, not a truncation artifact.

**Staleness marker (the honest caveat):** this is a Measurement. If
the source tree's imports change, the encoded relation can silently
diverge from the live graph. Re-verify by regenerating the JSON and
recomputing the three BFS down-sets over its `edges` before citing.

## The global answer — COMPUTED, NOT KERNEL-CHECKED

The s879 computation over the full 387-module graph (re-verified
independently at encoding time except where noted):

- **β₁ over F₂ = 0 globally**: the rank of the 2-boundary (over the
  2447773 filled triangles) saturates the 36086-dimensional cycle
  space of the nerve's 1-skeleton (387 vertices, 36463 overlap edges,
  10 components). *The rank computation itself is quoted from the s879
  run; the cycle-space dimension, component count, and triangle counts
  were recomputed at encoding time and match.*
- **No cone point**: no module lies in every down-set (re-verified).
- **3018 hollow triangles** (re-verified): the local obstruction motif
  is real; globally each such loop bounds through chains of filled
  triangles passing outside its own three down-sets.
- A full-scale kernel certificate is infeasible today at this
  encoding's cost model (36463 nerve edges, 2447773 filled triangles);
  this file kernel-checks the smallest motif only.

Coefficients: the global computation uses **F₂ — the swap subgroup
{1, genuine↔specified} — only**, an abelian shadow of the
`Equiv.Perm ProofKind` coefficients used by the kernel witness below
and by `H1CechBlocked`. Global F₂-triviality does not decide the
full-Perm question, and none of this decides `H1CechBlocked` (an iff
against the classifier's `.specified` bucket) for the live graph. It
does mean that, over the swap shadow, the live graph currently sits on
the *antecedent side* of paper §6's falsifier 1 (Ĥ¹ trivial while the
`.specified` bucket is nonempty) — modulo exactly the two caveats
above: computed-not-kernel-checked, and F₂-not-full-Perm.

## What lands

- `LiveV` / `imp` — the fragment, as a `Fintype` vertex type with a
  decidable edge relation (13 arms, one per live edge).
- A decidability layer for `MemDown imp`: the down-set table
  `downList`, closure + path-exhibition proofs, and a `Decidable`
  instance — so `decide` closes the down-set characterizations
  (`down_cylindrical` / `down_infoMedium` / `down_discreteness`), the
  three overlaps, and the empty triple intersection.
- `liveHollow_overlap_AB` / `_AC` / `_BC` — the gluing witnesses: the
  Linter, the pure-kernel guard, and Brainfuck.
- `liveHollow_triple_empty` — no module lies under all three roots.
- **`live_import_hollow_h1`** — the headline: the genuine↔specified
  swap 1-cocycle on the cover `[cylindrical, infoMedium, discreteness]`
  is a 1-cocycle and not a 1-coboundary (`CechSet.H1Nontrivial`),
  by the s711 `TriangleWitness` proof shape on real data.
-/

namespace PhysProof.Metatheory.LiveImportHollow

open PhysProof.Awareness
open PhysProof.CategoryTheory.CechSet

-- ─────────────────────────────────────────────────────────────────
-- The fragment: 11 live modules, 13 live direct-import edges
-- ─────────────────────────────────────────────────────────────────

-- The enum deriving handler must unfold the List-to-Multiset coercion
-- in its generated completeness proof on Lean 4.36.
set_option backward.isDefEq.respectTransparency false in
/-- The 11 modules of the live fragment: the union of the full
    transitive-import down-sets of the three roots (s879 export).
    Constructor ↦ full module name:

    * `cylindrical`  = `PhysProof.Analysis.Measure.Cylindrical` (root A)
    * `infoMedium`   = `PhysProof.Foundations.ConstructorTheory.InformationMedium` (root B)
    * `discreteness` = `PhysProof.Wheeler.Discreteness` (root C)
    * `assertPK`     = `PhysProof.Util.AssertPureKernel`
    * `linter`       = `PhysProof.Linter`
    * `cellular`     = `PhysProof.Foundations.CellularAutomata`
    * `task`         = `PhysProof.Foundations.ConstructorTheory.Task`
    * `brainfuck`    = `PhysProof.Foundations.ItFromBit.Brainfuck`
    * `gapDetector`  = `PhysProof.Foundations.ItFromBit.GapDetector`
    * `interpreter`  = `PhysProof.Foundations.ItFromBit.Interpreter`
    * `wheelerBasic` = `PhysProof.Wheeler.Basic` -/
inductive LiveV
  | cylindrical
  | infoMedium
  | discreteness
  | assertPK
  | linter
  | cellular
  | task
  | brainfuck
  | gapDetector
  | interpreter
  | wheelerBasic
  deriving DecidableEq, Fintype

/-- The 13 live direct-import edges among the 11 fragment modules —
    a verbatim transcription of every `.module-import-graph.json` edge
    whose endpoints both lie in the fragment (which, by import-closure
    of the fragment, is every live edge OUT of a fragment vertex). -/
def impB : LiveV → LiveV → Bool
  | .cylindrical,  .assertPK     => true
  | .cylindrical,  .linter       => true
  | .cellular,     .brainfuck    => true
  | .infoMedium,   .task         => true
  | .infoMedium,   .gapDetector  => true
  | .infoMedium,   .linter       => true
  | .task,         .linter       => true
  | .gapDetector,  .brainfuck    => true
  | .gapDetector,  .interpreter  => true
  | .interpreter,  .brainfuck    => true
  | .discreteness, .wheelerBasic => true
  | .discreteness, .cellular     => true
  | .discreteness, .assertPK     => true
  | _,             _             => false

/-- `imp a b` — module `a` directly imports module `b` (live edge).
    Stated as a decidable `Prop` so the Čech definitions of
    `CechSetCohomology.lean` apply verbatim with `V := LiveV`. -/
def imp (a b : LiveV) : Prop := impB a b = true

instance : DecidableRel imp :=
  fun a b => inferInstanceAs (Decidable (impB a b = true))

/-- No self-imports — the mirror of the toy witnesses' `edges_irrefl`
    and the acyclicity Lean's build system guarantees for real
    imports. -/
theorem imp_irrefl : ∀ v : LiveV, ¬ imp v v := by decide

-- Kernel-checked fragment statistics: 11 modules, 13 edges.
example : Fintype.card LiveV = 11 := by decide
example :
    (Finset.univ.filter fun p : LiveV × LiveV => imp p.1 p.2).card = 13 := by
  decide

-- ─────────────────────────────────────────────────────────────────
-- The decidability layer: down-sets as a verified table
-- ─────────────────────────────────────────────────────────────────

/-- The claimed transitive-import down-set of each fragment module,
    as a table. `memDown_iff_mem_downList` proves the table correct
    against `Relation.ReflTransGen` (both directions), which is what
    makes `MemDown imp` decidable and lets `decide` verify every
    down-set claim below in the kernel. -/
def downList : LiveV → List LiveV
  | .cylindrical  => [.cylindrical, .assertPK, .linter]
  | .infoMedium   =>
      [.infoMedium, .task, .linter, .gapDetector, .brainfuck, .interpreter]
  | .discreteness =>
      [.discreteness, .wheelerBasic, .cellular, .brainfuck, .assertPK]
  | .assertPK     => [.assertPK]
  | .linter       => [.linter]
  | .cellular     => [.cellular, .brainfuck]
  | .task         => [.task, .linter]
  | .brainfuck    => [.brainfuck]
  | .gapDetector  => [.gapDetector, .brainfuck, .interpreter]
  | .interpreter  => [.interpreter, .brainfuck]
  | .wheelerBasic => [.wheelerBasic]

/-- Every module is in its own table row (reflexivity of the table). -/
theorem self_mem_downList : ∀ m : LiveV, m ∈ downList m := by decide

/-- The table is closed under the edge relation: one kernel-checked
    sweep over all 11 × 11 × 11 instances. -/
theorem downList_closed :
    ∀ m a b : LiveV, a ∈ downList m → imp a b → b ∈ downList m := by
  decide

/-- Soundness of the table: reachability implies table membership
    (induction along `ReflTransGen`, one step at a time through
    `downList_closed`). -/
theorem mem_downList_of_memDown {m v : LiveV} (h : MemDown imp m v) :
    v ∈ downList m := by
  have h' : Relation.ReflTransGen imp m v := h
  clear h
  induction h' with
  | refl => exact self_mem_downList m
  | tail _ e ih => exact downList_closed m _ _ ih e

set_option linter.unusedSimpArgs false in
/-- Completeness of the table: every table entry is genuinely
    reachable — 27 exhibited import paths (11 reflexive, 13 direct
    edges, 3 two-step compositions). -/
theorem memDown_of_mem_downList :
    ∀ m v : LiveV, v ∈ downList m → MemDown imp m v := by
  intro m v hv
  cases m with
  | cylindrical =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
    · exact memDown_of_imports imp (by decide)
  | infoMedium =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
    · exact memDown_of_imports imp (by decide)
    · exact memDown_of_imports imp (by decide)
    · exact Relation.ReflTransGen.tail
        (memDown_of_imports imp
          (show imp .infoMedium .gapDetector by decide))
        (show imp .gapDetector .brainfuck by decide)
    · exact Relation.ReflTransGen.tail
        (memDown_of_imports imp
          (show imp .infoMedium .gapDetector by decide))
        (show imp .gapDetector .interpreter by decide)
  | discreteness =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
    · exact memDown_of_imports imp (by decide)
    · exact Relation.ReflTransGen.tail
        (memDown_of_imports imp
          (show imp .discreteness .cellular by decide))
        (show imp .cellular .brainfuck by decide)
    · exact memDown_of_imports imp (by decide)
  | assertPK =>
    simp only [downList, List.mem_singleton] at hv
    rcases hv with rfl
    exact memDown_self imp _
  | linter =>
    simp only [downList, List.mem_singleton] at hv
    rcases hv with rfl
    exact memDown_self imp _
  | cellular =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
  | task =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
  | brainfuck =>
    simp only [downList, List.mem_singleton] at hv
    rcases hv with rfl
    exact memDown_self imp _
  | gapDetector =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
    · exact memDown_of_imports imp (by decide)
  | interpreter =>
    simp only [downList, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl
    · exact memDown_self imp _
    · exact memDown_of_imports imp (by decide)
  | wheelerBasic =>
    simp only [downList, List.mem_singleton] at hv
    rcases hv with rfl
    exact memDown_self imp _

/-- The table IS reachability. This iff is what turns `MemDown imp`
    into a decidable predicate on the fragment. -/
theorem memDown_iff_mem_downList (m v : LiveV) :
    MemDown imp m v ↔ v ∈ downList m :=
  ⟨mem_downList_of_memDown, memDown_of_mem_downList m v⟩

instance (m v : LiveV) : Decidable (MemDown imp m v) :=
  decidable_of_iff _ (memDown_iff_mem_downList m v).symm

instance (i j : LiveV) : Decidable (Overlaps imp i j) :=
  decidable_of_iff (∃ v, MemDown imp i v ∧ MemDown imp j v) Iff.rfl

-- ─────────────────────────────────────────────────────────────────
-- The three down-sets, kernel-verified by decide
-- ─────────────────────────────────────────────────────────────────

/-- **Kernel-checked**: the live down-set of root A is
    `{cylindrical, assertPK, linter}`. -/
theorem down_cylindrical :
    ∀ v : LiveV, MemDown imp .cylindrical v ↔
      (v = .cylindrical ∨ v = .assertPK ∨ v = .linter) := by
  decide

/-- **Kernel-checked**: the live down-set of root B is
    `{infoMedium, task, linter, gapDetector, brainfuck, interpreter}`. -/
theorem down_infoMedium :
    ∀ v : LiveV, MemDown imp .infoMedium v ↔
      (v = .infoMedium ∨ v = .task ∨ v = .linter ∨
       v = .gapDetector ∨ v = .brainfuck ∨ v = .interpreter) := by
  decide

/-- **Kernel-checked**: the live down-set of root C is
    `{discreteness, wheelerBasic, cellular, brainfuck, assertPK}`. -/
theorem down_discreteness :
    ∀ v : LiveV, MemDown imp .discreteness v ↔
      (v = .discreteness ∨ v = .wheelerBasic ∨ v = .cellular ∨
       v = .brainfuck ∨ v = .assertPK) := by
  decide

-- ─────────────────────────────────────────────────────────────────
-- The nerve of the live cover: three overlaps, empty triple
-- ─────────────────────────────────────────────────────────────────

/-- The live cover: the three fragment roots, mirroring
    `TriangleWitness.tops` on measured data. -/
def liveCover : List LiveV := [.cylindrical, .infoMedium, .discreteness]

/-- Root A reaches the Linter (direct live edge). -/
theorem memDown_cylindrical_linter : MemDown imp .cylindrical .linter :=
  memDown_of_imports imp (by decide)

/-- Root B reaches the Linter (direct live edge). -/
theorem memDown_infoMedium_linter : MemDown imp .infoMedium .linter :=
  memDown_of_imports imp (by decide)

/-- Root A reaches the pure-kernel guard (direct live edge). -/
theorem memDown_cylindrical_assertPK : MemDown imp .cylindrical .assertPK :=
  memDown_of_imports imp (by decide)

/-- Root C reaches the pure-kernel guard (direct live edge). -/
theorem memDown_discreteness_assertPK : MemDown imp .discreteness .assertPK :=
  memDown_of_imports imp (by decide)

/-- Root B reaches Brainfuck (via the gap detector — two live edges). -/
theorem memDown_infoMedium_brainfuck : MemDown imp .infoMedium .brainfuck :=
  memDown_of_mem_downList _ _ (by decide)

/-- Root C reaches Brainfuck (via cellular automata — two live edges). -/
theorem memDown_discreteness_brainfuck :
    MemDown imp .discreteness .brainfuck :=
  memDown_of_mem_downList _ _ (by decide)

/-- **Gluing witness A∩B**: the down-sets of `Cylindrical` and
    `InformationMedium` overlap — at the Linter, and (kernel-checked
    via `down_cylindrical`/`down_infoMedium`) ONLY at the Linter. -/
theorem liveHollow_overlap_AB : Overlaps imp .cylindrical .infoMedium :=
  ⟨.linter, memDown_cylindrical_linter, memDown_infoMedium_linter⟩

/-- **Gluing witness A∩C**: the down-sets of `Cylindrical` and
    `Discreteness` overlap — at the pure-kernel guard, and only
    there. -/
theorem liveHollow_overlap_AC : Overlaps imp .cylindrical .discreteness :=
  ⟨.assertPK, memDown_cylindrical_assertPK, memDown_discreteness_assertPK⟩

/-- **Gluing witness B∩C**: the down-sets of `InformationMedium` and
    `Discreteness` overlap — at Brainfuck, and only there. -/
theorem liveHollow_overlap_BC : Overlaps imp .infoMedium .discreteness :=
  ⟨.brainfuck, memDown_infoMedium_brainfuck, memDown_discreteness_brainfuck⟩

-- The three overlaps are singletons (kernel-checked): the Linter, the
-- pure-kernel guard, and Brainfuck — one shared module per pair.
example :
    ∀ v : LiveV, MemDown imp .cylindrical v → MemDown imp .infoMedium v →
      v = .linter := by decide
example :
    ∀ v : LiveV, MemDown imp .cylindrical v → MemDown imp .discreteness v →
      v = .assertPK := by decide
example :
    ∀ v : LiveV, MemDown imp .infoMedium v → MemDown imp .discreteness v →
      v = .brainfuck := by decide

/-- **The hollow interior, on live data**: no module lies in all three
    down-sets. With the three pairwise overlaps this makes the nerve
    of the live cover a hollow triangle — the s711 obstruction shape,
    measured rather than invented. -/
theorem liveHollow_triple_empty :
    ¬ ∃ v : LiveV, MemDown imp .cylindrical v ∧
      MemDown imp .infoMedium v ∧ MemDown imp .discreteness v := by
  decide

/-- Elimination form of `liveHollow_triple_empty`, mirroring the toy
    witnesses' `no_common_abc` for use in the cocycle case bash. -/
theorem no_common_ABC (v : LiveV) (hA : MemDown imp .cylindrical v)
    (hB : MemDown imp .infoMedium v) (hC : MemDown imp .discreteness v) :
    False :=
  liveHollow_triple_empty ⟨v, hA, hB, hC⟩

-- ─────────────────────────────────────────────────────────────────
-- The headline: Ĥ¹ nontriviality of the live cover
-- ─────────────────────────────────────────────────────────────────

/-- The witness 1-cochain on the live nerve: the genuine↔specified
    swap (`TriangleWitness.sigma`, reused — it is the same bucket
    reassignment) on the (unordered) nerve edge
    `{cylindrical, infoMedium}`, identity elsewhere. -/
def gLive : OneCochain LiveV (Equiv.Perm ProofKind) := fun i j =>
  if (i = .cylindrical ∧ j = .infoMedium) ∨
     (i = .infoMedium ∧ j = .cylindrical) then
    TriangleWitness.sigma
  else 1

set_option linter.unusedSimpArgs false in
/-- **`gLive` is a 1-cocycle** on the live cover. The cocycle
    condition is only tested on triples whose down-sets share a
    module; the only genuinely 3-element triple is
    `{cylindrical, infoMedium, discreteness}`, whose common
    intersection is empty on the live data (`no_common_ABC`), and
    every degenerate triple reduces to `sigma * sigma = 1` (the swap
    is an involution) or a trivial group identity — exactly the s711
    `gW_isOneCocycle` argument, on measured edges. -/
theorem gLive_isOneCocycle : IsOneCocycle imp liveCover gLive := by
  intro i hi j hj k hk hov
  simp only [liveCover, List.mem_cons, List.mem_singleton,
    List.not_mem_nil, or_false] at hi hj hk
  rcases hi with rfl | rfl | rfl <;> rcases hj with rfl | rfl | rfl <;>
    rcases hk with rfl | rfl | rfl <;>
    first
      | (obtain ⟨v, h1, h2, h3⟩ := hov
         exact (no_common_ABC v (by assumption) (by assumption)
           (by assumption)).elim)
      | simp [gLive, TriangleWitness.sigma, Equiv.swap_mul_self]

/-- **`gLive` is not a 1-coboundary.** Any 0-cochain `h` producing it
    would satisfy `h infoMedium = h discreteness` (edge B∩C at
    Brainfuck carries `1`) and `h cylindrical = h discreteness` (edge
    A∩C at the pure-kernel guard carries `1`), hence
    `h cylindrical = h infoMedium` — but then the A∩B edge at the
    Linter would carry `1`, not the swap. The loop around the live
    hollow triangle cannot be untwisted — the s711
    `gW_not_isOneCoboundary` argument, on measured overlaps. -/
theorem gLive_not_isOneCoboundary : ¬ IsOneCoboundary imp liveCover gLive := by
  rintro ⟨h, hh⟩
  have hab := hh .cylindrical (by decide) .infoMedium (by decide)
    ⟨.linter, memDown_cylindrical_linter, memDown_infoMedium_linter⟩
  have hbc := hh .infoMedium (by decide) .discreteness (by decide)
    ⟨.brainfuck, memDown_infoMedium_brainfuck, memDown_discreteness_brainfuck⟩
  have hac := hh .cylindrical (by decide) .discreteness (by decide)
    ⟨.assertPK, memDown_cylindrical_assertPK, memDown_discreteness_assertPK⟩
  rw [show gLive .cylindrical .infoMedium = TriangleWitness.sigma by
    simp [gLive]] at hab
  rw [show gLive .infoMedium .discreteness = 1 by simp [gLive]] at hbc
  rw [show gLive .cylindrical .discreteness = 1 by simp [gLive]] at hac
  have hbc' : h .infoMedium = h .discreteness := mul_inv_eq_one.mp hbc.symm
  have hac' : h .cylindrical = h .discreteness := mul_inv_eq_one.mp hac.symm
  have hσ : TriangleWitness.sigma = 1 := by
    rw [hab, hac', ← hbc']
    simp
  exact TriangleWitness.sigma_ne_one hσ

/-- **HEADLINE — Ĥ¹ nontriviality on live data.** The down-set cover
    of the three live roots `[Cylindrical, InformationMedium,
    Discreteness]` carries a kernel-checked 1-cocycle (the
    genuine↔specified swap on one overlap) that is not a coboundary,
    with coefficients in honest-count bucket reassignments. This is
    `SheafOfSorries`' hollow-triangle obstruction
    (`H1_cech_blocked_unconditional`, s711) with the invented
    six-vertex graph replaced by a measured fragment of the project's
    own import graph — the mathematics is identical; only the DAG is
    now real. Scope honesty: this is the LOCAL motif over its own
    three-set cover; the GLOBAL Ĥ¹ of the full 387-module nerve is
    computed trivial over F₂ coefficients (s879, not kernel-checked —
    see the module docstring). -/
theorem live_import_hollow_h1 :
    H1Nontrivial imp liveCover (Equiv.Perm ProofKind) :=
  ⟨gLive, gLive_isOneCocycle, gLive_not_isOneCoboundary⟩

-- ─────────────────────────────────────────────────────────────────
-- Inline regression checks
-- ─────────────────────────────────────────────────────────────────

#check @live_import_hollow_h1
#check @liveHollow_triple_empty
#check @gLive_isOneCocycle
#check @gLive_not_isOneCoboundary

-- decide reaches through the decidability layer: the overlaps and
-- the down-set facts close by kernel computation alone.
example : Overlaps imp .cylindrical .infoMedium := by decide
example : Overlaps imp .cylindrical .discreteness := by decide
example : Overlaps imp .infoMedium .discreteness := by decide
-- Overlaps genuinely vary on the fragment: two distinct leaves share
-- nothing.
example : ¬ Overlaps imp .assertPK .linter := by decide
-- Sanity: direct edges are down-set membership; non-edges are not
-- reachability (the Linter imports nothing back).
example : imp .cylindrical .linter := by decide
example : ¬ MemDown imp .linter .cylindrical := by decide
-- The swap is an involution (the degenerate cocycle cases rely on
-- this).
example : TriangleWitness.sigma * TriangleWitness.sigma = 1 :=
  Equiv.swap_mul_self _ _

end PhysProof.Metatheory.LiveImportHollow

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry Metatheory.LiveImportHollow.live_import_hollow_h1
assert_no_sorry Metatheory.LiveImportHollow.gLive_isOneCocycle
assert_no_sorry Metatheory.LiveImportHollow.gLive_not_isOneCoboundary
assert_no_sorry Metatheory.LiveImportHollow.liveHollow_overlap_AB
assert_no_sorry Metatheory.LiveImportHollow.liveHollow_overlap_AC
assert_no_sorry Metatheory.LiveImportHollow.liveHollow_overlap_BC
assert_no_sorry Metatheory.LiveImportHollow.liveHollow_triple_empty
assert_no_sorry Metatheory.LiveImportHollow.memDown_iff_mem_downList
assert_no_sorry Metatheory.LiveImportHollow.down_cylindrical
assert_no_sorry Metatheory.LiveImportHollow.down_infoMedium
assert_no_sorry Metatheory.LiveImportHollow.down_discreteness
end PhysProof
-- ============================================================
-- Pure-kernel guards: the whole headline chain rests on nothing but
-- propext / Classical.choice / Quot.sound.
namespace PhysProof.Metatheory.LiveImportHollow
assert_pure_kernel live_import_hollow_h1
assert_pure_kernel gLive_isOneCocycle
assert_pure_kernel gLive_not_isOneCoboundary
assert_pure_kernel liveHollow_overlap_AB
assert_pure_kernel liveHollow_overlap_AC
assert_pure_kernel liveHollow_overlap_BC
assert_pure_kernel liveHollow_triple_empty
assert_pure_kernel memDown_iff_mem_downList
end PhysProof.Metatheory.LiveImportHollow
-- ============================================================
