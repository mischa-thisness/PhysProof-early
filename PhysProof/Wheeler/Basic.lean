/- @dashboard
id: wheeler_basic
label: Wheeler — Catalogue Scaffolding
phase: 10
difficulty: easy
blocks: wheeler_catalogue
blockedBy:
desc: Shared scaffolding for the Wheeler "Universe as a Computer" subtree — the FormalStatus honesty-bucket enum, the reading-cluster enum, the 48-entry metaphor index, and the MetaphorEntry carrier. No physics here; this is the spine the per-cluster files and the Catalogue omnibus hang on.
relevance: John Wheeler's c.1980 list "The Universe as a Computer: Possible Meanings of the Metaphor" enumerates 48 readings of the metaphor. This subtree formalizes the mathematical kernel behind each metaphor that has one, and honestly records (per the project's honest-count discipline) which metaphors have a genuine theorem, which reuse an existing one, which are only structural, and which are philosophical with no tractable formal core.
ref: Wheeler (c.1980), "The Universe as a Computer: Possible Meanings of the Metaphor"
links:
  - It from Bit / Information, Physics, Quantum (Wheeler 1989) | https://en.wikipedia.org/wiki/John_Archibald_Wheeler | wiki
  - Digital physics (Wikipedia) | https://en.wikipedia.org/wiki/Digital_physics | wiki
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This file is the structural spine for PhysProof's formalization of John Wheeler's c.1980 list "The Universe as a Computer: Possible Meanings of the Metaphor," which enumerates forty-eight readings of the slogan that physical reality is computational, ranging from sober serial/parallel/network machine models through Landauer thermodynamics and cellular-automaton discreteness to frankly philosophical provocations. Rather than encode any physics, the module supplies the carriers the per-cluster theorem files and the Catalogue omnibus hang on, and it does so as an explicit instance of the project's honest-count discipline: the inductive FormalStatus enum sorts each metaphor into hasKernel (a new sorry-free theorem captures a genuine kernel), reuseCited (an existing sorry-free PhysProof theorem already does), structuralOnly (a labeled definition with no nonvacuous claim), or philosophical (no tractable formal core, addressed in prose only). It defines the seven-way Cluster enum, the index type MetaphorId as Fin 48, the MetaphorEntry structure bundling id, cluster, and status, and the entry constructor. The single proposition, card_metaphorId, proves Fintype.card MetaphorId = 48 by simp — deliberately a Fintype cardinality check rather than a vacuous rfl on a literal. There is no experimental content here; the empirical and physical theorems live downstream, and the docstrings stress that assigning a status is a curatorial judgment, not a theorem. Formalization status: zero sorrys and zero axioms; the three "sorry" tokens grep finds are all docstring prose. The file is honestly complete as scaffolding.
-/

/- PLAIN
Think of a museum building a wing of card-catalogue drawers for 48 numbered exhibits: this file is the empty cabinet and the colored honesty tags, not the exhibits themselves. It lays out forty-eight labeled drawers (the **MetaphorId** index), seven themed rooms to group them, and a tag on each drawer that reads either "we have a real proof," "another room already proves it," "we only labeled it," or "this is just philosophy." The one thing it actually checks is that the cabinet holds exactly 48 drawers, no more and no fewer.
confidence: 80
breaks: The drawn grid is schematic — a few sample drawers and four tag colors, not literally 48 drawers or 7 rooms; and the cabinet image undersells that the four tags are truth-in-labeling buckets and that the count is proved by a cardinality argument rather than by restating 48.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="12" y="14" width="56" height="52" rx="1.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="30.67" y1="14" x2="30.67" y2="66" stroke="var(--text2)"/>
  <line x1="49.33" y1="14" x2="49.33" y2="66" stroke="var(--text2)"/>
  <line x1="12" y1="31.33" x2="68" y2="31.33" stroke="var(--text2)"/>
  <line x1="12" y1="48.67" x2="68" y2="48.67" stroke="var(--text2)"/>
  <line x1="17.3" y1="40" x2="25.3" y2="40" stroke="var(--text2)"/>
  <line x1="36" y1="40" x2="44" y2="40" stroke="var(--text2)"/>
  <line x1="54.7" y1="40" x2="62.7" y2="40" stroke="var(--text2)"/>
  <circle cx="21.3" cy="22.7" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="58.7" cy="22.7" r="3" stroke="var(--green)"/>
  <circle cx="21.3" cy="57.3" r="3" stroke="var(--amber)"/>
  <circle cx="58.7" cy="57.3" r="3" stroke="var(--red)"/>
</svg>
-/

import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Logic.Function.Basic

/-!
# Wheeler's "Universe as a Computer" — scaffolding

John Archibald Wheeler's c.1980 list *"The Universe as a Computer: Possible
Meanings of the Metaphor"* enumerates 48 distinct readings of the slogan, from
sober computer-science models (serial/parallel/network machines) through
thermodynamics of computation (Landauer, Margolus–Levitin), discreteness
(cellular automata, lattices), to frankly philosophical provocations
("the universe is half-mental").

This file is the **scaffolding** for the `PhysProof.Wheeler` subtree. It carries
no physics. It defines:

* `FormalStatus` — the honesty bucket each metaphor lands in (genuine new
  theorem / reuse of an existing theorem / structural-only definition /
  philosophical with no tractable core);
* `Cluster` — the seven reading-clusters the essay groups the 48 entries into;
* `MetaphorId` — the index type `Fin 48` (entry *k* is `⟨k-1, _⟩`);
* `MetaphorEntry` — the carrier `(number, cluster, status)` the `Catalogue`
  omnibus tabulates.

**Honesty note.** Assigning a metaphor a `FormalStatus` is a *curatorial*
judgment, not a theorem. The load-bearing content lives in the per-cluster files
(the actual theorems) and in their docstrings' FORMALIZATION GAP lines, never in
the classification map itself. See `PhysProof/Wheeler/Catalogue.lean`.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-- The honest status PhysProof assigns to a Wheeler metaphor's *formalizable
core*. This is the project's honest-count discipline applied to a list of
metaphors rather than to a list of `sorry`s.

* `hasKernel` — a **new, sorry-free** theorem in this subtree captures a genuine
  mathematical kernel of the metaphor (e.g. finitism ⇒ eventual periodicity).
* `reuseCited` — an **existing sorry-free** PhysProof theorem already captures
  the kernel; this subtree cites it rather than duplicating it (e.g. the Fredkin
  gate's bijectivity for reversibility).
* `structuralOnly` — the informal notion is captured by a **labeled
  `def`/`structure`** with no theorem attached; honest, because there is content
  to *define* but no nonvacuous claim to *prove* (e.g. a self-model carrier).
* `philosophical` — there is **no tractable formal core**; the metaphor is
  addressed in prose only. Manufacturing a theorem here would be dishonest. -/
inductive FormalStatus
  | hasKernel
  | reuseCited
  | structuralOnly
  | philosophical
  deriving DecidableEq, Repr, Inhabited

/-- The seven reading-clusters the essay groups Wheeler's 48 metaphors into.
Each maps to one Lean file in this subtree. -/
inductive Cluster
  /-- 1–7, 13: serial / parallel / network / finite / infinite / homogeneous. -/
  | architecture
  /-- 8–9, 24–25, 34: reduction to information / Boolean logic / mathematics. -/
  | infoLogicMath
  /-- 14–15, 28, 30, 46: digital vs analogue, cellular automata, lattice, finitism. -/
  | discreteness
  /-- 16, 22, 35, 36: mechanism / determinism / clock / (a)synchrony / reversibility. -/
  | mechanism
  /-- 7-refutation, 23, 47: thermodynamic & holographic limits on computation. -/
  | thermoHolography
  /-- 10, 12, 17, 18, 19, 20, 26, 29, 38, 39, 43: programmability / simulation /
      self-model / mind / illusion. -/
  | simulationMind
  /-- 21, 27, 31–33, 37, 40–42, 44–45, 48: memory / recursion / lifelike /
      cognition / administration / process. -/
  | memoryProcessLife
  deriving DecidableEq, Repr, Inhabited

/-- Wheeler's list has exactly 48 numbered entries; a metaphor is indexed by
`Fin 48` (the human-facing number *k* is `(i : MetaphorId).val + 1`). -/
abbrev MetaphorId := Fin 48

/-- A single catalogue row: the metaphor's index, the cluster it primarily
belongs to, and the honest formal status of its kernel. The human-readable
title and the cited Lean anchor live in `Catalogue.lean`'s per-entry
docstrings, not in this carrier (titles are prose, not data to compute on). -/
structure MetaphorEntry where
  id : MetaphorId
  cluster : Cluster
  status : FormalStatus
  deriving DecidableEq, Repr

/-- Convenience constructor from a 1-based metaphor number. -/
def entry (k : MetaphorId) (c : Cluster) (s : FormalStatus) : MetaphorEntry :=
  ⟨k, c, s⟩

/-- There really are 48 metaphor indices — a sanity check that `MetaphorId`
counts Wheeler's list, proved by `Fintype` cardinality (not by `rfl` on a
literal, which would say nothing). -/
theorem card_metaphorId : Fintype.card MetaphorId = 48 := by
  simp [MetaphorId]

#check (FormalStatus.hasKernel)
#check (Cluster.architecture)
#check @entry
#check card_metaphorId

end PhysProof.Wheeler
