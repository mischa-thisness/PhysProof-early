/- @dashboard
id: holographic_entropy_cone
label: Holographic Entropy Cone
phase: 6
difficulty: hard
blocks:
blockedBy: holographic_entropy, qd_density_operator
desc: The discrete (graph min-cut / bit-thread) holographic entropy cone. Subadditivity, strong subadditivity, and monogamy of mutual information are the constraints that cut out realizable entanglement-entropy vectors. This is the genuinely-provable, finite-combinatorial face of holography -- the analogue of the 2D SU(N) exact solution for the Yang-Mills pillar.
relevance: The Ryu-Takayanagi dictionary makes entanglement entropy of a boundary region equal to a minimal bulk surface; in the discrete bit-thread / graph model that minimal surface is a graph MIN-CUT. Min-cut = max-flow = entropy is information theory wearing a geometry hat. For at most four boundary regions the holographic entropy cone is cut out exactly by subadditivity + strong subadditivity + monogamy of mutual information (MMI). SA and SSA hold for ALL quantum states; MMI is the special inequality that distinguishes holographic (geometric) states -- so MMI carries the geometric content. This pillar proves the inequalities that follow from submodularity in-house and isolates MMI as the open brick.
diffRationale: Hard but tractable -- unlike the continuum RT formula (minimal surfaces in AdS, which needs Riemannian / minimal-surface infrastructure absent from both Mathlib and the project), the DISCRETE cone is finite combinatorics on weighted graphs. SA and SSA are submodularity, provable now. MMI is the genuine multi-session content (Hayden-Headrick-Maloney; bit-thread proof Cui et al.); full graph realization of the cone is Bao-Nezami-Ooguri-Stoica-Sully-Walter.
ref: Hayden-Headrick-Maloney (2011); Bao-Nezami-Ooguri-Stoica-Sully-Walter (2015); Cui-Hayden-He-Headrick-Stoica-Walter (2018)
url: https://en.wikipedia.org/wiki/Holographic_principle
links:
  - Holographic principle (Wikipedia) | https://en.wikipedia.org/wiki/Holographic_principle | wiki
  - Strong subadditivity of quantum entropy (Wikipedia) | https://en.wikipedia.org/wiki/Strong_subadditivity_of_quantum_entropy | wiki
  - Hayden, Headrick, Maloney, Holographic mutual information is monogamous (2011) | https://arxiv.org/abs/1107.2940 | paper
  - Bao et al., The Holographic Entropy Cone (2015) | https://arxiv.org/abs/1505.07839 | paper
  - Cui et al., Bit Threads and Holographic Monogamy (2018) | https://arxiv.org/abs/1808.05234 | paper
  - Holographic Entropy Cone (PhysProof) | https://physproof.thisness.us/ | dashboard
integrity: 100
findings: 0
contagion: 0
-/
/- NARRATIVE
The holographic entropy cone is the set of entanglement-entropy vectors that
a holographic (geometric) state can produce. In the discrete Ryu-Takayanagi /
bit-thread picture each region's entropy is a graph MIN-CUT, and the cone is
cut out -- for at most four boundary regions -- by exactly three families of
linear inequalities: subadditivity (SA), strong subadditivity (SSA), and
monogamy of mutual information (MMI). SA and SSA hold for every quantum state
and both follow from a single structural fact: the entropy is a submodular
set function. MMI is special: it holds for holographic states and can be
violated by generic quantum states, so it carries the geometric content.
This file builds the cone framework in-house, proves SA and SSA from
submodularity, exhibits a genuine non-trivial witness (the product-state
entropy vector S(X) = |X|, which is holographic), gives a real finite-graph
cut function, and isolates the two open bricks: that the graph cut function is
submodular (the geometry-to-inequality seed) and that MMI is independent of
SA and SSA (the statement that MMI is genuinely extra content). It does NOT
claim the Page curve or unitarity of evaporation -- both are open in physics
and would be vacuous restatements; the honest deliverable is the cone.
-/
/- REFERENCES
PAPER: Hayden, Headrick, Maloney, "Holographic mutual information is monogamous", Phys. Rev. D 87 (2013) 046003
  url: https://arxiv.org/abs/1107.2940
  arxiv: 1107.2940
  doi: 10.1103/PhysRevD.87.046003
  cited_by: 400
  "Monogamy of mutual information (MMI) -- the holographic-specific inequality beyond SA and SSA"

PAPER: Bao, Nezami, Ooguri, Stoica, Sully, Walter, "The Holographic Entropy Cone", JHEP 09 (2015) 130
  url: https://arxiv.org/abs/1505.07839
  arxiv: 1505.07839
  doi: 10.1007/JHEP09(2015)130
  cited_by: 350
  "The cone for n regions; for n <= 4 it is exactly SA + SSA + MMI, realized by graph min-cut models"

PAPER: Cui, Hayden, He, Headrick, Stoica, Walter, "Bit Threads and Holographic Monogamy", Commun. Math. Phys. 376 (2019) 609
  url: https://arxiv.org/abs/1808.05234
  arxiv: 1808.05234
  doi: 10.1007/s00220-019-03510-8
  cited_by: 120
  "Max-flow / min-cut (bit-thread) proof of MMI -- the combinatorial route this pillar targets"
-/

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Lemmas
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Tactic
import Mathlib.Util.AssertNoSorry
import PhysProof.Linter

/-!
# The Holographic Entropy Cone (discrete / graph min-cut)

The provable, finite-combinatorial face of holography. See the module header
for the physics. The mathematical spine:

* `EntropyVector ι` -- an entropy assignment `S : Finset ι -> R` on subsystems
  indexed by `ι`, with `S` nonnegative and `S empty = 0`.
* `Submodular` -- the lattice inequality `f (X∪Y) + f (X∩Y) ≤ f X + f Y`.
* `Subadditivity`, `StrongSubadditivity`, `ArakiLieb`, `MonogamyMI` -- the
  cone-defining inequalities in their disjoint-region forms.
* `subadditivity_of_submodular`, `strongSubadditivity_of_submodular` -- the
  genuine bridge: submodularity gives SA and SSA.
* `cardModel` -- the product-state witness `S(X) = |X|`; proved holographic.
* `cut`, `cut_nonneg`, `cut_empty` -- a real finite-graph cut function.

Open bricks (honest `sorry`, in-house build targets, NOT vacuous):

* `cut_submodular` -- the graph cut function is submodular (geometry seed).
* `mmi_independent_of_sa_ssa` -- MMI is not implied by SA and SSA (MMI is the
  genuine geometric content; this is the headline open brick).
-/

namespace PhysProof.Targets.HolographicEntropyCone

variable {ι : Type*} [DecidableEq ι]

/-- An entropy assignment on subsystems indexed by `ι`: a nonnegative set
function vanishing on the empty subsystem. (Real entropies of quantum states
are exactly the vectors realizable this way.) -/
structure EntropyVector (ι : Type*) [DecidableEq ι] where
  /-- Entropy of a subsystem (a finite set of indices). -/
  S : Finset ι → ℝ
  /-- Entropy is nonnegative. -/
  nonneg : ∀ A, 0 ≤ S A
  /-- The empty subsystem carries no entropy. -/
  empty : S ∅ = 0

/-- Mutual information `I(A:B) = S(A) + S(B) - S(A ∪ B)`. -/
def mutualInfo (E : EntropyVector ι) (A B : Finset ι) : ℝ :=
  E.S A + E.S B - E.S (A ∪ B)

/-- A set function is *submodular* when `f(X∪Y) + f(X∩Y) ≤ f(X) + f(Y)`.
For graph cut functions this is the structural source of SA and SSA. -/
def Submodular (f : Finset ι → ℝ) : Prop :=
  ∀ X Y, f (X ∪ Y) + f (X ∩ Y) ≤ f X + f Y

/-- **Subadditivity (SA).** `S(A ∪ B) ≤ S(A) + S(B)` for disjoint regions,
i.e. mutual information is nonnegative. Holds for every quantum state. -/
def Subadditivity (E : EntropyVector ι) : Prop :=
  ∀ A B, Disjoint A B → E.S (A ∪ B) ≤ E.S A + E.S B

/-- **Strong subadditivity (SSA).** `S(A∪B∪C) + S(B) ≤ S(A∪B) + S(B∪C)` for
pairwise-disjoint regions (Lieb-Ruskai). Holds for every quantum state. -/
def StrongSubadditivity (E : EntropyVector ι) : Prop :=
  ∀ A B C, Disjoint A B → Disjoint B C → Disjoint A C →
    E.S (A ∪ B ∪ C) + E.S B ≤ E.S (A ∪ B) + E.S (B ∪ C)

/-- **Araki-Lieb (AL).** `|S(A) - S(B)| ≤ S(A ∪ B)` for disjoint regions. -/
def ArakiLieb (E : EntropyVector ι) : Prop :=
  ∀ A B, Disjoint A B → |E.S A - E.S B| ≤ E.S (A ∪ B)

/-- **Monogamy of mutual information (MMI).**
`S(A) + S(B) + S(C) + S(A∪B∪C) ≤ S(A∪B) + S(A∪C) + S(B∪C)` for
pairwise-disjoint regions, equivalently `I(A:BC) ≥ I(A:B) + I(A:C)`. This is
the holographic-specific inequality: it can be violated by generic quantum
states and carries the geometric content of the cone. -/
def MonogamyMI (E : EntropyVector ι) : Prop :=
  ∀ A B C, Disjoint A B → Disjoint B C → Disjoint A C →
    E.S A + E.S B + E.S C + E.S (A ∪ B ∪ C)
      ≤ E.S (A ∪ B) + E.S (A ∪ C) + E.S (B ∪ C)

/-- An entropy vector is **holographic** when it is submodular (hence SA, SSA)
and monogamous. For at most four regions this is exactly the holographic
entropy cone (Bao et al. 2015). -/
def IsHolographic (E : EntropyVector ι) : Prop :=
  Submodular E.S ∧ MonogamyMI E

/-! ## The bridge: submodularity gives subadditivity and strong subadditivity -/

/-- Submodularity implies subadditivity: instantiate at `X = A`, `Y = B` and
use `A ∩ B = ∅`, `S ∅ = 0`. -/
theorem subadditivity_of_submodular (E : EntropyVector ι)
    (h : Submodular E.S) : Subadditivity E := by
  intro A B hAB
  have key := h A B
  rw [Finset.disjoint_iff_inter_eq_empty.mp hAB, E.empty] at key
  linarith

/-- Submodularity implies strong subadditivity: instantiate at
`X = A ∪ B`, `Y = B ∪ C`, using `(A∪B) ∪ (B∪C) = A∪B∪C` and, since
`A ∩ C = ∅`, `(A∪B) ∩ (B∪C) = B`. -/
theorem strongSubadditivity_of_submodular (E : EntropyVector ι)
    (h : Submodular E.S) : StrongSubadditivity E := by
  intro A B C _ _ hAC
  have hU : (A ∪ B) ∪ (B ∪ C) = A ∪ B ∪ C := by
    ext x; simp only [Finset.mem_union]; tauto
  have hI : (A ∪ B) ∩ (B ∪ C) = B := by
    ext x
    simp only [Finset.mem_inter, Finset.mem_union]
    constructor
    · rintro ⟨hx1, hx2⟩
      rcases hx1 with hA | hB
      · rcases hx2 with hB | hC
        · exact hB
        · exact absurd hC (Finset.disjoint_left.mp hAC hA)
      · exact hB
    · intro hB; exact ⟨Or.inr hB, Or.inl hB⟩
  have key := h (A ∪ B) (B ∪ C)
  rw [hU, hI] at key
  linarith

/-- Holographic vectors satisfy subadditivity and strong subadditivity (the
proved face of the cone). The remaining inequality, `MonogamyMI`, is recorded
in `IsHolographic` itself. -/
theorem subadditivity_and_ssa_of_isHolographic (E : EntropyVector ι)
    (h : IsHolographic E) : Subadditivity E ∧ StrongSubadditivity E :=
  ⟨subadditivity_of_submodular E h.1, strongSubadditivity_of_submodular E h.1⟩

/-! ## A genuine non-trivial witness: the product-state entropy vector

`S(X) = |X|` is the entropy vector of a product of maximally-mixed qubits (an
unentangled "thermal" state). It is submodular (cardinality is modular) and
monogamous, hence holographic -- so the cone is genuinely inhabited by a
non-degenerate vector, not merely by the zero vector. -/

/-- The product-state entropy vector `S(X) = |X|`. -/
def cardModel (ι : Type*) [DecidableEq ι] : EntropyVector ι where
  S := fun A => (A.card : ℝ)
  nonneg := fun A => by positivity
  empty := by simp

/-- Card of a disjoint union splits additively (from `card_union_add_card_inter`). -/
private theorem card_union_of_disjoint' {s t : Finset ι} (h : Disjoint s t) :
    (s ∪ t).card = s.card + t.card := by
  have h' := Finset.card_union_add_card_inter s t
  rw [Finset.disjoint_iff_inter_eq_empty.mp h, Finset.card_empty] at h'
  omega

/-- `cardModel` is submodular -- in fact modular: cardinality satisfies
`|X∪Y| + |X∩Y| = |X| + |Y|`. -/
theorem cardModel_submodular (ι : Type*) [DecidableEq ι] :
    Submodular (cardModel ι).S := by
  intro X Y
  change ((X ∪ Y).card : ℝ) + ((X ∩ Y).card : ℝ) ≤ (X.card : ℝ) + (Y.card : ℝ)
  have h : ((X ∪ Y).card : ℝ) + ((X ∩ Y).card : ℝ) = (X.card : ℝ) + (Y.card : ℝ) := by
    exact_mod_cast Finset.card_union_add_card_inter X Y
  linarith

/-- `cardModel` is monogamous -- with equality, since cardinality is additive
over disjoint unions. -/
theorem cardModel_monogamy (ι : Type*) [DecidableEq ι] :
    MonogamyMI (cardModel ι) := by
  intro A B C hAB hBC hAC
  change (A.card : ℝ) + (B.card : ℝ) + (C.card : ℝ) + ((A ∪ B ∪ C).card : ℝ)
      ≤ ((A ∪ B).card : ℝ) + ((A ∪ C).card : ℝ) + ((B ∪ C).card : ℝ)
  have eAB := card_union_of_disjoint' hAB
  have eAC := card_union_of_disjoint' hAC
  have eBC := card_union_of_disjoint' hBC
  have hABC : Disjoint (A ∪ B) C := Finset.disjoint_union_left.mpr ⟨hAC, hBC⟩
  have eABC := card_union_of_disjoint' hABC
  have keyN : A.card + B.card + C.card + (A ∪ B ∪ C).card
      = (A ∪ B).card + (A ∪ C).card + (B ∪ C).card := by omega
  have keyR : (A.card : ℝ) + (B.card : ℝ) + (C.card : ℝ) + ((A ∪ B ∪ C).card : ℝ)
      = ((A ∪ B).card : ℝ) + ((A ∪ C).card : ℝ) + ((B ∪ C).card : ℝ) := by
    exact_mod_cast keyN
  linarith

/-- The product-state vector is holographic: the cone is genuinely inhabited
by a non-degenerate witness. -/
theorem cardModel_isHolographic (ι : Type*) [DecidableEq ι] :
    IsHolographic (cardModel ι) :=
  ⟨cardModel_submodular ι, cardModel_monogamy ι⟩

/-! ## The geometry side: a finite-graph cut function

In the bit-thread / Ryu-Takayanagi discrete model, a region's entropy is the
minimal cut of a finite bulk graph. Here is the cut function itself (unit
weights, counting edges crossing the boundary `S | Sᶜ`); the genuine seed
`cut_submodular` and the full min-cut realization are the build-out. -/

section GraphMinCut

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Unit-weight cut of a finite simple graph: the number of edges with one
endpoint in `S` and the other outside it (counted as ordered crossing pairs
from `S` to `Sᶜ`). -/
noncomputable def cut (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) : ℝ :=
  ∑ u ∈ S, ∑ v ∈ Sᶜ, if G.Adj u v then (1 : ℝ) else 0

/-- The cut weight is nonnegative. -/
theorem cut_nonneg (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) :
    0 ≤ cut G S := by
  unfold cut
  refine Finset.sum_nonneg (fun u _ => Finset.sum_nonneg (fun v _ => ?_))
  split_ifs <;> norm_num

/-- The empty region has no cut. -/
theorem cut_empty (G : SimpleGraph V) [DecidableRel G.Adj] : cut G ∅ = 0 := by
  unfold cut; simp

/-- **OPEN BRICK 1 (geometry → submodularity).** The finite-graph cut function
is submodular. This is the classical fact (each edge contributes no more to
`cut(X∪Y) + cut(X∩Y)` than to `cut(X) + cut(Y)`, by case analysis on which
side its endpoints fall) from which the min-cut region-entropy inherits SA and
SSA. In-house build target -- not Mathlib-blocked, finite combinatorics.
NOTE: documented open brick; do not discharge by weakening the statement. -/
theorem cut_submodular (G : SimpleGraph V) [DecidableRel G.Adj] :
    Submodular (cut G) := by
  -- TODO: edge double-counting / casework on endpoint membership.
  sorry

end GraphMinCut

/-! ## The headline open brick: MMI is genuinely extra

Subadditivity and strong subadditivity hold for every quantum state, but
monogamy of mutual information does not -- it is the inequality that
distinguishes holographic (geometric) states. The statement below records
that MMI is *independent* of SA and SSA: there is an entropy vector satisfying
both yet violating MMI. This is why MMI carries the geometric content and is
the real multi-session target (Hayden-Headrick-Maloney; bit-thread proof
Cui et al.). -/

/-- **OPEN BRICK 2 (MMI is the content).** Monogamy of mutual information is
not implied by subadditivity and strong subadditivity: some four-region
entropy vector satisfies SA and SSA but violates MMI. (A generic, non-graph
entropy vector witnesses this; e.g. a four-party state outside the holographic
cone.) In-house build target.
NOTE: documented open brick; do not discharge by weakening the statement. -/
theorem mmi_independent_of_sa_ssa :
    ∃ E : EntropyVector (Fin 4),
      Subadditivity E ∧ StrongSubadditivity E ∧ ¬ MonogamyMI E := by
  -- TODO: exhibit a concrete four-region vector (e.g. perfect-tensor / random
  -- stabilizer entropies) satisfying SA + SSA but failing MMI.
  sorry

/-! ## Sanity checks (the proved face is genuine and instantiates) -/

assert_no_sorry subadditivity_of_submodular
assert_no_sorry strongSubadditivity_of_submodular
assert_no_sorry subadditivity_and_ssa_of_isHolographic
assert_no_sorry card_union_of_disjoint'
assert_no_sorry cardModel_submodular
assert_no_sorry cardModel_monogamy
assert_no_sorry cardModel_isHolographic
assert_no_sorry cut_nonneg
assert_no_sorry cut_empty

#check (cardModel_isHolographic (Fin 3) : IsHolographic (cardModel (Fin 3)))

example : Subadditivity (cardModel (Fin 3)) :=
  (subadditivity_and_ssa_of_isHolographic (cardModel (Fin 3))
    (cardModel_isHolographic (Fin 3))).1

example : StrongSubadditivity (cardModel (Fin 3)) :=
  (subadditivity_and_ssa_of_isHolographic (cardModel (Fin 3))
    (cardModel_isHolographic (Fin 3))).2

end PhysProof.Targets.HolographicEntropyCone
