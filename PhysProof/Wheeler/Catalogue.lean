/- @dashboard
id: wheeler_catalogue
label: Wheeler — Catalogue & Honest-Count Omnibus (all 48)
phase: 10
difficulty: medium
blocks:
blockedBy: wheeler_basic, wheeler_architecture, wheeler_inforeduction, wheeler_discreteness, wheeler_reversibility, wheeler_thermodynamics, wheeler_simulation
desc: The capstone of the Wheeler subtree. classifyMetaphor assigns every one of Wheeler's 48 metaphors an honest FormalStatus (hasKernel / reuseCited / structuralOnly / philosophical), and classifyMetaphor_uses_all_buckets proves the classification is surjective — all four honesty buckets are genuinely non-empty across the 48, so the subtree is neither all-theorem triumphalism nor all-prose hand-waving. Also carries the reused recursion semigroup (metaphors 32/33) and structural Memory / AdminHierarchy carriers (27/41/44/45). Mirrors the RevElephantTaxonomy "tautology of construction" honesty framing.
relevance: This file is where the honest-count discipline meets Wheeler's list. The classification is a curatorial judgment, not a theorem; its load-bearing content is the per-metaphor anchors. The omnibus proves the non-degeneracy claim that actually matters: across 48 metaphors we found genuine kernels (17), reusable existing theorems (9), honest structural carriers (11), and frankly philosophical entries with no tractable formal core (11) — and we did not pretend any was something it is not.
ref: Wheeler (c.1980) all 48 metaphors; session-247 honest-count framework; RevElephantTaxonomy pattern
links:
  - Honest-count framework (witness depth) | docs/WITNESS-DEPTH.md | doc
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
John Wheeler's "It from Bit" speculation came with a list of forty-eight metaphors casting the universe as a computer, and the honest question is how many of these admit real mathematics versus pure poetry. This capstone of the Wheeler subtree answers that with an auditable verdict rather than a slogan. The central definition, classifyMetaphor : MetaphorId -> FormalStatus, assigns each of the forty-eight entries one of four honest statuses: hasKernel for genuine new sorry-free theorems (e.g. metaphor 5 to NetworkMachine.asyncStep_comm, 46 to finitism_eventual_periodicity), reuseCited for existing PhysProof theorems (28 to reversible_CA_information_conservation, 47 to the Bekenstein bound), structuralOnly for carrier defs like Memory and AdminHierarchy, and philosophical for entries with no tractable formal core. Following the RevElephantTaxonomy "tautology of construction" framing, the map is a curatorial judgment compiled to Lean; the load-bearing content is the per-metaphor anchors, not the keyword theorem. classifyMetaphor_uses_all_buckets proves the classification is surjective (every bucket non-empty), and count_hasKernel, count_reuseCited, count_structuralOnly, count_philosophical plus counts_partition pin the exact 17/9/11/11 tally by kernel decide, machine-checking the prose. The empirical reach is indirect, through cited physics theorems (Landauer, Bekenstein, Lloyd). The file is fully proved with zero open sorrys and zero axioms; the three textual "sorry" matches are prose, and assert_pure_kernel guards certify classical-logic-only, project-axiom-free proofs.
-/

/- PLAIN
Imagine a quality-control inspector working down a list of forty-eight slogans about "the universe is a computer," pressing one of four honest stamps onto each and dropping it into the matching bin: this one has a real proof behind it (green), this one reuses a proof we already have, this one is just a labeled empty box, and this one is frankly only poetry (amber). A separate tally machine then certifies that all four bins actually got used and counts exactly how many landed in each (17, 9, 11, and 11), so nobody can later claim the pile is all triumphs or all hand-waving. The point of the **classifyMetaphor** sorter is the refusal to pretend a slogan is more than it is.
confidence: 73
breaks: The four non-empty bins capture the surjectivity check, but the drawing cannot show the exact 17/9/11/11 counts or that the real content is the named theorem anchored behind each "genuine" stamp rather than the sorter itself.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="7" y1="9" x2="29" y2="9" stroke="var(--text2)"/>
  <line x1="7" y1="14" x2="29" y2="14" stroke="var(--text2)"/>
  <line x1="7" y1="19" x2="25" y2="19" stroke="var(--text2)"/>
  <rect x="41" y="7" width="17" height="9" rx="1.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="49.5" y1="16" x2="49.5" y2="30" stroke="var(--green)"/>
  <polyline points="46,26 49.5,30 53,26" stroke="var(--green)"/>
  <rect x="6" y="46" width="14" height="20" stroke="var(--green)"/>
  <rect x="23" y="46" width="14" height="20" stroke="var(--text2)"/>
  <rect x="40" y="46" width="14" height="20" stroke="var(--text2)"/>
  <rect x="57" y="46" width="14" height="20" stroke="var(--amber)"/>
  <circle cx="13" cy="57" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="30" cy="57" r="2.6" stroke="var(--text2)"/>
  <circle cx="47" cy="57" r="2.6" stroke="var(--text2)"/>
  <circle cx="64" cy="57" r="3" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Wheeler.Basic
import PhysProof.Wheeler.Architecture
import PhysProof.Wheeler.InformationReduction
import PhysProof.Wheeler.Discreteness
import PhysProof.Wheeler.Reversibility
import PhysProof.Wheeler.Thermodynamics
import PhysProof.Wheeler.Simulation
import Mathlib.Logic.Function.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Wheeler — the catalogue and the honest-count omnibus (all 48 metaphors)

This capstone does two things.

**(1) It classifies every metaphor.** `classifyMetaphor : MetaphorId → FormalStatus`
assigns each of Wheeler's 48 entries one of four honest statuses:

* `hasKernel` (17 metaphors) — a genuine new sorry-free theorem in this subtree
  (e.g. 46 → `finitism_eventual_periodicity`, 16 → `finite_reversible_trichotomy`,
  5 → `NetworkMachine.asyncStep_comm`,
  7 → `wheeler_finite_energy_bounds_orthogonalization_time`);
* `reuseCited` (9) — an existing sorry-free PhysProof theorem captures it (e.g. 28 →
  `reversible_CA_information_conservation`, 23/47 → Landauer/Bekenstein);
* `structuralOnly` (11) — an honest carrier `def`/`structure`, no theorem (e.g. 18 →
  `SelfModel`, 44/45 → `AdminHierarchy`);
* `philosophical` (11) — no tractable formal core; prose only (e.g. 26, 43 mind;
  39, 48 process).

**(2) It proves the classification is non-degenerate.**
`classifyMetaphor_uses_all_buckets` shows `classifyMetaphor` is *surjective*: each of
the four buckets is genuinely inhabited across the 48. This is the honest-count claim
that matters — the subtree is neither triumphalist (not everything is a theorem) nor
evasive (not everything is "philosophical"). We found real kernels where they exist,
reused what the project already proved, defined carriers where there was structure to
define, and openly admitted no formal core where there is none.

## Reading guide — what the classification is and is not

Following `PhysProof.Foundations.Metatheory.RevElephantTaxonomy`, the classification
map is a **curatorial judgment compiled into Lean**, not a discovered theorem.
`classifyMetaphor` is *defined* to record our honest verdict per metaphor; the
surjectivity proof says only that our verdicts span all four buckets. The
load-bearing content is elsewhere: in the per-cluster theorems and, above all, in
each metaphor's docstring/anchor naming *which* concrete declaration witnesses its
status. A reader who stops at the `theorem` keyword would over-read it; read the
anchors.

**FORMALIZATION GAP.** `classifyMetaphor_uses_all_buckets` proves a fact about *our
classification function*, not about Wheeler's universe. That all four honesty buckets
are used is a statement about how honestly we engaged the list, nothing more. The
recursion semigroup and the structural carriers below carry the same finite/abstract
caveats as their home clusters.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-! ## Reused recursion kernel (metaphors 32, 33) -/

/-- **Metaphor 32/33 — a single recursive operation forms an iteration semigroup
(reused).** Running one recursive operation `f` for `m + n` steps equals running it
`n` then `m` — a re-export of `serialRun_add` (Architecture.lean). This is the honest
core of "a single iterative or recursive operation repeating itself" (32) and "more
or less homogeneous ... recursive processes" (33): the ℕ-indexed family of iterates
is a monoid action. -/
theorem recursive_iteration_semigroup {S : Type*} (f : S → S) (m n : ℕ) (x : S) :
    serialRun f (m + n) x = serialRun f m (serialRun f n x) :=
  serialRun_add f m n x

/-! ## Structural carriers (metaphors 27, 41, 44, 45) -/

/-- **Metaphor 27/41 carrier — memory.** A store with read and write operations
(Wheeler's "finite or infinite computer-like memory", and 41's content-addressable /
holonomic memory). `structuralOnly`: it defines the read/write interface; it asserts
no theorem about physical memory. -/
structure Memory (S A : Type*) where
  /-- Read a value out of the store. -/
  read : S → A
  /-- Write a value into the store. -/
  write : A → S → S

/-- **Metaphor 44/45 carrier — an administrative hierarchy.** A "supervises"
relation among administrators/processes (Wheeler's "great hierarchical network of
specialized administrators", and 44's control-from-a-distance). `structuralOnly`. -/
structure AdminHierarchy (ι : Type*) where
  /-- `supervises a b` : administrator `a` controls/oversees `b`. -/
  supervises : ι → ι → Prop

/-! ## The honest-count classification of all 48 metaphors -/

/-- The honest `FormalStatus` of every one of Wheeler's 48 metaphors. The metaphor
*number* is `i.val + 1`. Each arm names the metaphor and, in the subtree docstrings,
its anchor. This map is a curatorial judgment compiled to Lean (see the reading
guide above), not a discovered theorem. -/
def classifyMetaphor (i : MetaphorId) : FormalStatus :=
  match i.val with
  -- Cluster A — architecture
  | 0  => .hasKernel       -- 1  serial computer            → serialRun_add
  | 1  => .hasKernel       -- 2  parallel array             → parallelRun_iterate
  | 2  => .reuseCited      -- 3  completely parallel        → parallelRun_iterate (metaphor 2's theorem; cited, not duplicated)
  | 3  => .structuralOnly  -- 4  hybrid serial+parallel     → (carrier)
  | 4  => .hasKernel       -- 5  hierarchy / network        → NetworkMachine.asyncStep_comm
  | 5  => .hasKernel       -- 6  finite/infinite set        → homogeneous_array_card
  | 6  => .hasKernel       -- 7  infinite power (refuted)   → wheeler_finite_energy_bounds…
  -- Cluster B — reduction to info / logic / math
  | 7  => .reuseCited      -- 8  reduce to math/numbers     → Kolmogorov invariance_theorem
  | 8  => .philosophical   -- 9  reduce to info/symbols (broad)
  | 9  => .structuralOnly  -- 10 instructible/programmable  → Programmable
  | 10 => .philosophical   -- 11 reduce at higher/lower level
  | 11 => .hasKernel       -- 12 equivalent if elaborate    → simulation_exists_injective_encoding
  | 12 => .hasKernel       -- 13 homogeneous/heterogeneous  → heterogeneous_array_card
  | 13 => .reuseCited      -- 14 digital/binary             → info_computation_card
  | 14 => .hasKernel       -- 15 analogue self-similarity   → digital_approximates_analogue
  | 15 => .hasKernel       -- 16 mechanical/reversible      → finite_reversible_trichotomy
  | 16 => .structuralOnly  -- 17 behaves like computer occ. → Programmable
  | 17 => .structuralOnly  -- 18 self-model                 → SelfModel
  | 18 => .hasKernel       -- 19 simulated accurately       → simulation_preserves_orbits
  | 19 => .structuralOnly  -- 20 projection/illusion        → ProgrammaticProjection
  | 20 => .philosophical   -- 21 all phenomena are computers
  | 21 => .reuseCited      -- 22 clock-like/synchronized    → parallelRun_iterate (synchronous lockstep)
  | 22 => .structuralOnly  -- 23 hierarchy of laws          → AdminHierarchy
  | 23 => .reuseCited      -- 24 reducible to computation   → Lloyd computational capacity
  | 24 => .hasKernel       -- 25 reduce to Boolean logic    → nand_functional_completeness
  | 25 => .philosophical   -- 26 mind / mind-like
  | 26 => .structuralOnly  -- 27 memory                     → Memory
  | 27 => .reuseCited      -- 28 cellular automata          → reversible_CA_information_conservation
  | 28 => .structuralOnly  -- 29 programmatic illusion      → ProgrammaticProjection
  | 29 => .hasKernel       -- 30 lattice/quantized          → ca_evolve_globalRule_comm
  | 30 => .philosophical   -- 31 quantum numbers reduce to one
  | 31 => .reuseCited      -- 32 single iterative operation → recursive_iteration_semigroup
  | 32 => .reuseCited      -- 33 iterative/recursive procs  → recursive_iteration_semigroup
  | 33 => .hasKernel       -- 34 info ⇔ computation         → infoComputation_bijective
  | 34 => .hasKernel       -- 35 asynchronous               → asyncStep_eq_of_ne
  | 35 => .hasKernel       -- 36 statistical/indeterministic→ funRel_deterministic
  | 36 => .philosophical   -- 37 lifelike/biological
  | 37 => .philosophical   -- 38 total computational reliance
  | 38 => .philosophical   -- 39 ultimate computers unknown
  | 39 => .philosophical   -- 40 cognitive processes
  | 40 => .structuralOnly  -- 41 holonomic/content-addressable memory → Memory
  | 41 => .philosophical   -- 42 anastomotic network
  | 42 => .philosophical   -- 43 half-mental
  | 43 => .structuralOnly  -- 44 controlled from a distance → AdminHierarchy
  | 44 => .structuralOnly  -- 45 administrative hierarchy   → AdminHierarchy
  | 45 => .hasKernel       -- 46 totally finitistic         → finitism_eventual_periodicity
  | 46 => .reuseCited      -- 47 centralized/bounded        → Bekenstein bound
  | 47 => .hasKernel       -- 48 time-asymmetric process    → finitism_periodic_of_bijective
  | _  => .philosophical   -- (unreachable: MetaphorId = Fin 48)

/-- **Honest-count omnibus — the classification uses all four buckets.**
`classifyMetaphor` is surjective onto `FormalStatus`: there is at least one metaphor
in each of `hasKernel`, `reuseCited`, `structuralOnly`, `philosophical`. So across
Wheeler's 48 metaphors the subtree contains genuine theorems, genuine reuse, honest
structural carriers, AND honest admissions of "no formal core" — it is neither
all-theorem triumphalism nor all-prose evasion.

This is the non-degeneracy fact that the honest-count discipline cares about; the
*content* is in the per-metaphor anchors (see `classifyMetaphor`), not in this
surjection. -/
theorem classifyMetaphor_uses_all_buckets : Function.Surjective classifyMetaphor := by
  intro s
  cases s with
  | hasKernel      => exact ⟨⟨0, by norm_num⟩, rfl⟩  -- metaphor 1
  | reuseCited     => exact ⟨⟨2, by norm_num⟩, rfl⟩  -- metaphor 3
  | structuralOnly => exact ⟨⟨3, by norm_num⟩, rfl⟩  -- metaphor 4
  | philosophical  => exact ⟨⟨8, by norm_num⟩, rfl⟩  -- metaphor 9

/-- A concrete read-off: metaphor 46 ("totally finitistic") really is classified as a
genuine kernel. -/
example : classifyMetaphor ⟨45, by norm_num⟩ = FormalStatus.hasKernel := rfl

/-- And metaphor 26 ("mind / mind-like") really is classified philosophical — we did
not manufacture a theorem for it. -/
example : classifyMetaphor ⟨25, by norm_num⟩ = FormalStatus.philosophical := rfl

/-! ### The honest-count tally is itself a theorem (s590)

`classifyMetaphor_uses_all_buckets` proves only that each bucket is *non-empty*.
The lemmas below go further: they pin the *exact* cardinality of every bucket by
kernel computation, so the prose tally "17 / 9 / 11 / 11" is machine-checked, not
asserted. This is the strongest form of the honest-count discipline applied to the
classifier itself — any future reclassification that contradicts the stated counts
fails to compile here. (It also certifies the s589 promotion of metaphor 5 from
`structuralOnly` to `hasKernel`: the counts moved 16/12 → 17/11, and these
theorems hold at the new values.) -/

/-- Exactly **17** metaphors carry a genuine new kernel. -/
theorem count_hasKernel :
    (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.hasKernel)).card = 17 := by
  decide

/-- Exactly **9** metaphors reuse an existing PhysProof theorem. -/
theorem count_reuseCited :
    (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.reuseCited)).card = 9 := by
  decide

/-- Exactly **11** metaphors are honest structural carriers. -/
theorem count_structuralOnly :
    (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.structuralOnly)).card = 11 := by
  decide

/-- Exactly **11** metaphors are frankly philosophical (no tractable formal core). -/
theorem count_philosophical :
    (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.philosophical)).card = 11 := by
  decide

/-- The four buckets **partition** all 48 metaphors: their cardinalities sum to the
full list, so every metaphor is counted exactly once — no gaps, no double-counting.
With the four exact counts above, the entire tally is machine-checked. -/
theorem counts_partition :
    (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.hasKernel)).card
      + (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.reuseCited)).card
      + (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.structuralOnly)).card
      + (Finset.univ.filter (fun m => classifyMetaphor m = FormalStatus.philosophical)).card
      = Fintype.card MetaphorId := by
  rw [card_metaphorId]; decide

#check @classifyMetaphor
#check @classifyMetaphor_uses_all_buckets
#check @recursive_iteration_semigroup
#check @Memory
#check @AdminHierarchy

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: classical logic alone, no project axiom, no sorry.
namespace PhysProof.Wheeler
assert_pure_kernel recursive_iteration_semigroup
assert_pure_kernel classifyMetaphor_uses_all_buckets
assert_pure_kernel count_hasKernel
assert_pure_kernel count_reuseCited
assert_pure_kernel count_structuralOnly
assert_pure_kernel count_philosophical
assert_pure_kernel counts_partition
end PhysProof.Wheeler
-- ============================================================
