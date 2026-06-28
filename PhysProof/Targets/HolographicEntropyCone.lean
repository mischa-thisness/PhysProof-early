/- @dashboard
id: holographic_entropy_cone
label: Holographic Entropy Cone
phase: 6
difficulty: hard
blocks:
blockedBy: holographic_entropy, qd_density_operator
desc: The discrete (graph min-cut / bit-thread) holographic entropy cone. Subadditivity, strong subadditivity, and monogamy of mutual information are the constraints that cut out realizable entanglement-entropy vectors. This is the genuinely-provable, finite-combinatorial face of holography -- the analogue of the 2D SU(N) exact solution for the Yang-Mills pillar.
relevance: The Ryu-Takayanagi dictionary makes entanglement entropy of a boundary region equal to a minimal bulk surface; in the discrete bit-thread / graph model that minimal surface is a graph MIN-CUT. Min-cut = max-flow = entropy is information theory wearing a geometry hat. For at most four boundary regions the holographic entropy cone is cut out exactly by subadditivity + strong subadditivity + monogamy of mutual information (MMI). SA and SSA hold for ALL quantum states; MMI is the special inequality that distinguishes holographic (geometric) states -- so MMI carries the geometric content. This pillar proves the inequalities that follow from submodularity in-house (graph-cut submodularity, the geometry seed) and, as of session 677, also proves MMI-independence via the GHZ-4 witness, leaving full graph realization of the cone as the remaining build-out.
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
cut function, and (session 677) closes both of its original open bricks: the
graph cut function IS submodular (the geometry-to-inequality seed, proved by
per-ordered-pair edge counting) and MMI IS independent of SA and SSA (witnessed
by the four-party GHZ entropy vector, which satisfies SA + SSA yet violates
MMI -- so MMI is genuinely extra content). It does NOT claim the Page curve or
unitarity of evaporation -- both are open in physics and would be vacuous
restatements; the honest deliverable is the cone, now with both inequality
seeds proved and the full graph realization of the cone left as build-out.
-/

/- PLAIN
Imagine sorting objects into groups and charting how 'tangled' each group is; any honest tangledness-chart must obey a rulebook of fairness inequalities. This file shows that two of those rules flow from one tidy overlap-discount principle -- the fencing to enclose two overlapping yards plus their shared patch never beats fencing each yard alone (that principle is called **submodular**) -- and even gives a literal fence-counting model on a graph that obeys it. It then exhibits a special 'everyone-flips-the-same-coin' arrangement that keeps the first two rules but breaks a third rule unique to the kind of tangledness geometry produces, proving that third rule is genuinely extra.
confidence: 66
breaks: Fenced yards capture submodularity but lose that these are quantum entanglement entropies and that the broken third rule (monogamy) encodes spacetime geometry via the Ryu-Takayanagi min-cut = max-flow dictionary.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="24" width="34" height="30" rx="3" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="26" y="38" width="34" height="28" rx="3" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="26" y="38" width="14" height="16" stroke="var(--amber)" stroke-width="1.6"/>
  <circle cx="16" cy="34" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="50" cy="57" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="66" cy="16" r="9" stroke="var(--amber)" stroke-width="2"/>
  <line x1="61" y1="13.5" x2="71" y2="13.5" stroke="var(--amber)"/>
  <line x1="61" y1="18.5" x2="71" y2="18.5" stroke="var(--amber)"/>
  <line x1="41" y1="31" x2="48" y2="27" stroke="var(--red)" stroke-width="2.4"/>
  <line x1="52" y1="25" x2="59" y2="21" stroke="var(--red)" stroke-width="2.4"/>
</svg>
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

Closed bricks (session 677, both proved sorry-free):

* `cut_submodular` -- the graph cut function is submodular (geometry seed): each
  ordered edge contributes no more to `cut(X∪Y) + cut(X∩Y)` than to
  `cut(X) + cut(Y)`, proved by lifting to a sum over all ordered vertex pairs.
* `mmi_independent_of_sa_ssa` -- MMI is not implied by SA and SSA, witnessed by
  the four-party GHZ entropy vector (`ghzModel`): it satisfies SA and SSA but
  violates MMI at the disjoint singletons, so MMI carries genuine extra
  (geometric) content.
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

/-- The product-state vector also satisfies the Araki-Lieb (triangle) bound
`|S(A) - S(B)| ≤ S(A ∪ B)`: for cardinalities on disjoint regions this is
`||A| - |B|| ≤ |A| + |B| = |A ∪ B|`. So `cardModel` lands on every face of the
cone -- SA, SSA, MMI, and Araki-Lieb. -/
theorem cardModel_arakiLieb (ι : Type*) [DecidableEq ι] : ArakiLieb (cardModel ι) := by
  intro A B hAB
  show |(A.card : ℝ) - (B.card : ℝ)| ≤ ((A ∪ B).card : ℝ)
  rw [card_union_of_disjoint' hAB]
  push_cast
  have hA : (0 : ℝ) ≤ (A.card : ℝ) := by positivity
  have hB : (0 : ℝ) ≤ (B.card : ℝ) := by positivity
  rw [abs_le]
  constructor <;> linarith

/-! ## The holographic entropy cone is a convex cone

The set of holographic entropy vectors is closed under addition and under
nonnegative scaling, so it is genuinely a *convex cone* -- which is what earns
the file its name. Both `Submodular` and `MonogamyMI` are systems of linear
inequalities in the entropy values, so they survive any nonnegative linear
combination. -/

/-- Pointwise sum of two entropy vectors (still nonnegative, still vanishing on
the empty subsystem). -/
def EntropyVector.add (E₁ E₂ : EntropyVector ι) : EntropyVector ι where
  S := fun A => E₁.S A + E₂.S A
  nonneg := fun A => add_nonneg (E₁.nonneg A) (E₂.nonneg A)
  empty := by rw [E₁.empty, E₂.empty]; ring

/-- Nonnegative scaling of an entropy vector. -/
def EntropyVector.smul (c : ℝ) (hc : 0 ≤ c) (E : EntropyVector ι) : EntropyVector ι where
  S := fun A => c * E.S A
  nonneg := fun A => mul_nonneg hc (E.nonneg A)
  empty := by rw [E.empty]; ring

@[simp] theorem EntropyVector.add_S (E₁ E₂ : EntropyVector ι) (A : Finset ι) :
    (E₁.add E₂).S A = E₁.S A + E₂.S A := rfl

@[simp] theorem EntropyVector.smul_S (c : ℝ) (hc : 0 ≤ c) (E : EntropyVector ι) (A : Finset ι) :
    (E.smul c hc).S A = c * E.S A := rfl

/-- Submodularity is closed under pointwise addition (add the two inequalities). -/
theorem Submodular.add {f g : Finset ι → ℝ} (hf : Submodular f) (hg : Submodular g) :
    Submodular (fun A => f A + g A) := by
  intro X Y
  have h1 := hf X Y
  have h2 := hg X Y
  show (f (X ∪ Y) + g (X ∪ Y)) + (f (X ∩ Y) + g (X ∩ Y)) ≤ (f X + g X) + (f Y + g Y)
  linarith

/-- Submodularity is closed under nonnegative scaling. -/
theorem Submodular.smul {c : ℝ} (hc : 0 ≤ c) {f : Finset ι → ℝ} (hf : Submodular f) :
    Submodular (fun A => c * f A) := by
  intro X Y
  show c * f (X ∪ Y) + c * f (X ∩ Y) ≤ c * f X + c * f Y
  rw [← mul_add, ← mul_add]
  exact mul_le_mul_of_nonneg_left (hf X Y) hc

/-- The cone is closed under addition: a sum of holographic vectors is
holographic. -/
theorem isHolographic_add {E₁ E₂ : EntropyVector ι}
    (h₁ : IsHolographic E₁) (h₂ : IsHolographic E₂) : IsHolographic (E₁.add E₂) := by
  refine ⟨h₁.1.add h₂.1, ?_⟩
  intro A B C hAB hBC hAC
  have m1 := h₁.2 A B C hAB hBC hAC
  have m2 := h₂.2 A B C hAB hBC hAC
  simp only [EntropyVector.add_S]
  linarith

/-- The cone is closed under nonnegative scaling: `c • E` is holographic for
`c ≥ 0`. -/
theorem isHolographic_smul {c : ℝ} (hc : 0 ≤ c) {E : EntropyVector ι}
    (h : IsHolographic E) : IsHolographic (E.smul c hc) := by
  refine ⟨h.1.smul hc, ?_⟩
  intro A B C hAB hBC hAC
  have m := h.2 A B C hAB hBC hAC
  simp only [EntropyVector.smul_S]
  nlinarith [mul_le_mul_of_nonneg_left m hc]

/-- **The holographic entropy cone is a convex cone.** Any nonnegative
combination `c₁ • E₁ + c₂ • E₂` of holographic vectors is again holographic.
This is the structural fact behind the name: the realizable region is cut out by
linear inequalities (SA, SSA, MMI), so it is closed under conic combination. -/
theorem isHolographic_conic_comb {c₁ c₂ : ℝ} (hc₁ : 0 ≤ c₁) (hc₂ : 0 ≤ c₂)
    {E₁ E₂ : EntropyVector ι} (h₁ : IsHolographic E₁) (h₂ : IsHolographic E₂) :
    IsHolographic ((E₁.smul c₁ hc₁).add (E₂.smul c₂ hc₂)) :=
  isHolographic_add (isHolographic_smul hc₁ h₁) (isHolographic_smul hc₂ h₂)

/-! ## Information-theoretic characterization (the textbook form)

The cone inequalities have standard names in information theory. Subadditivity
is exactly nonnegativity of mutual information `I(A:B) = S(A)+S(B)-S(A∪B)`, and
monogamy of mutual information is exactly nonpositivity of the *tripartite
information* `I₃`. These restatements make the `mutualInfo` definition do real
work and connect the cone to the form used in the holography literature. -/

/-- Subadditivity is exactly nonnegativity of mutual information. -/
theorem mutualInfo_nonneg (E : EntropyVector ι) (h : Subadditivity E)
    {A B : Finset ι} (hAB : Disjoint A B) : 0 ≤ mutualInfo E A B := by
  have := h A B hAB
  unfold mutualInfo
  linarith

/-- Tripartite information `I₃(A:B:C) = S(A)+S(B)+S(C) - S(A∪B) - S(A∪C) -
S(B∪C) + S(A∪B∪C)`. Monogamy of mutual information is precisely `I₃ ≤ 0`; for
generic (non-holographic) states `I₃` can be positive. -/
def tripartiteInfo (E : EntropyVector ι) (A B C : Finset ι) : ℝ :=
  E.S A + E.S B + E.S C - E.S (A ∪ B) - E.S (A ∪ C) - E.S (B ∪ C) + E.S (A ∪ B ∪ C)

/-- The standard identity `I₃ = I(A:B) + I(A:C) - I(A:B∪C)`: tripartite
information is the failure of mutual information to be additive over `B, C`. -/
theorem tripartiteInfo_eq_mutualInfo (E : EntropyVector ι) (A B C : Finset ι) :
    tripartiteInfo E A B C
      = mutualInfo E A B + mutualInfo E A C - mutualInfo E A (B ∪ C) := by
  unfold tripartiteInfo mutualInfo
  rw [Finset.union_assoc]
  ring

/-- **MMI is exactly nonpositivity of tripartite information.** This is the form
in which monogamy is usually stated in the holography literature: holographic
states have `I₃ ≤ 0` for all pairwise-disjoint regions, and that is what
distinguishes them. -/
theorem mmi_iff_tripartite_nonpos (E : EntropyVector ι) :
    MonogamyMI E ↔ ∀ A B C : Finset ι, Disjoint A B → Disjoint B C → Disjoint A C →
      tripartiteInfo E A B C ≤ 0 := by
  unfold MonogamyMI tripartiteInfo
  constructor
  · intro h A B C hab hbc hac
    have := h A B C hab hbc hac
    linarith
  · intro h A B C hab hbc hac
    have := h A B C hab hbc hac
    linarith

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
  -- Lift every cut to a sum over all *ordered vertex pairs*, folding the region
  -- memberships into the summand so the four cut terms share one index set
  -- (`univ ×ˢ univ`). Then submodularity is a pointwise fact per ordered pair.
  have cutEq : ∀ S : Finset V, cut G S
      = ∑ u, ∑ v, if u ∈ S ∧ v ∉ S then (if G.Adj u v then (1 : ℝ) else 0) else 0 := by
    intro S
    unfold cut
    rw [← Fintype.sum_ite_mem S]
    refine Finset.sum_congr rfl (fun u _ => ?_)
    by_cases hu : u ∈ S
    · simp only [hu, if_true, true_and, ← Finset.mem_compl]
      rw [Fintype.sum_ite_mem Sᶜ]
    · simp [hu]
  intro X Y
  rw [cutEq (X ∪ Y), cutEq (X ∩ Y), cutEq X, cutEq Y,
      ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum (fun u _ => ?_)
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum (fun v _ => ?_)
  -- Per ordered pair `(u, v)`: the indicator of "crosses the boundary of `S`"
  -- is submodular in `S`, and the edge weight is nonnegative. Casework on which
  -- of `X`, `Y` each endpoint lands in collapses all the `if`s.
  have hw : (0 : ℝ) ≤ if G.Adj u v then (1 : ℝ) else 0 := by split_ifs <;> norm_num
  by_cases hux : u ∈ X <;> by_cases huy : u ∈ Y <;>
    by_cases hvx : v ∈ X <;> by_cases hvy : v ∈ Y <;>
    simp [hux, huy, hvx, hvy] <;> linarith [hw]

/-- The graph cut function packaged as an `EntropyVector`: it is nonnegative and
vanishes on the empty region (`cut_nonneg`, `cut_empty`) and -- by
`cut_submodular` -- submodular. This makes the geometry side of the dictionary
literal: a finite-graph min-cut **is** an entropy vector. -/
noncomputable def cutEntropyVector (G : SimpleGraph V) [DecidableRel G.Adj] :
    EntropyVector V where
  S := cut G
  nonneg := cut_nonneg G
  empty := cut_empty G

/-- **The payoff of `cut_submodular`.** The graph-cut entropy vector satisfies
subadditivity -- the region entropies of a discrete bit-thread / min-cut model
obey `S(A∪B) ≤ S(A) + S(B)`, inherited directly from cut submodularity. -/
theorem cutEntropyVector_subadditivity (G : SimpleGraph V) [DecidableRel G.Adj] :
    Subadditivity (cutEntropyVector G) :=
  subadditivity_of_submodular (cutEntropyVector G) (cut_submodular G)

/-- **The payoff of `cut_submodular`, continued.** The graph-cut entropy vector
satisfies strong subadditivity `S(A∪B∪C) + S(B) ≤ S(A∪B) + S(B∪C)`, again
inherited from cut submodularity via the in-house bridge. Together with
`cutEntropyVector_subadditivity` this is the discrete Ryu-Takayanagi statement:
min-cut region entropies live on the SA + SSA face of the entropy cone. -/
theorem cutEntropyVector_strongSubadditivity (G : SimpleGraph V) [DecidableRel G.Adj] :
    StrongSubadditivity (cutEntropyVector G) :=
  strongSubadditivity_of_submodular (cutEntropyVector G) (cut_submodular G)

end GraphMinCut

/-! ## The headline open brick: MMI is genuinely extra

Subadditivity and strong subadditivity hold for every quantum state, but
monogamy of mutual information does not -- it is the inequality that
distinguishes holographic (geometric) states. The statement below records
that MMI is *independent* of SA and SSA: there is an entropy vector satisfying
both yet violating MMI. This is why MMI carries the geometric content and is
the real multi-session target (Hayden-Headrick-Maloney; bit-thread proof
Cui et al.). -/

/-- The four-party GHZ entropy function: `S(X) = 0` exactly when `X` is empty or
the whole system (the GHZ state is pure, so it and its complement carry no
entropy), and `S(X) = 1` otherwise. This is the entropy vector of
`(|0000⟩ + |1111⟩)/√2`, a genuine quantum state — hence it satisfies SA and SSA
— that lies **outside** the holographic cone, so it violates MMI. -/
def ghzS (X : Finset (Fin 4)) : ℕ := if X = ∅ ∨ X = Finset.univ then 0 else 1

/-- The GHZ-4 entropy vector as an `EntropyVector`. -/
def ghzModel : EntropyVector (Fin 4) where
  S := fun X => (ghzS X : ℝ)
  nonneg := fun X => by positivity
  empty := by simp [ghzS]

@[simp] private theorem ghzModel_S (X : Finset (Fin 4)) :
    ghzModel.S X = (ghzS X : ℝ) := rfl

/-- **OPEN BRICK 2 (MMI is the content)** — now closed by a concrete witness.
Monogamy of mutual information is not implied by subadditivity and strong
subadditivity: the four-party GHZ entropy vector satisfies SA and SSA but
violates MMI (at the disjoint singletons `{0}, {1}, {2}`, MMI would demand
`1+1+1+1 ≤ 1+1+1`). This is exactly why MMI carries the geometric content of
the holographic cone — it is genuinely extra (Hayden-Headrick-Maloney). -/
theorem mmi_independent_of_sa_ssa :
    ∃ E : EntropyVector (Fin 4),
      Subadditivity E ∧ StrongSubadditivity E ∧ ¬ MonogamyMI E := by
  -- The GHZ-4 vector. SA and SSA are finite facts over `Finset (Fin 4)` (checked
  -- at the ℕ level, then cast); MMI fails at the three disjoint singletons.
  refine ⟨ghzModel, ?_, ?_, ?_⟩
  · -- Subadditivity
    intro A B _
    simp only [ghzModel_S]
    have hN : ∀ A B : Finset (Fin 4), Disjoint A B → ghzS (A ∪ B) ≤ ghzS A + ghzS B := by
      decide
    exact_mod_cast hN A B ‹_›
  · -- Strong subadditivity
    intro A B C _ _ _
    simp only [ghzModel_S]
    have hN : ∀ A B C : Finset (Fin 4), Disjoint A B → Disjoint B C → Disjoint A C →
        ghzS (A ∪ B ∪ C) + ghzS B ≤ ghzS (A ∪ B) + ghzS (B ∪ C) := by
      decide
    exact_mod_cast hN A B C ‹_› ‹_› ‹_›
  · -- MMI fails at the disjoint singletons {0}, {1}, {2}
    intro hmmi
    have h := hmmi {0} {1} {2} (by decide) (by decide) (by decide)
    have e0 : ghzS ({0} : Finset (Fin 4)) = 1 := by decide
    have e1 : ghzS ({1} : Finset (Fin 4)) = 1 := by decide
    have e2 : ghzS ({2} : Finset (Fin 4)) = 1 := by decide
    have e012 : ghzS (({0} : Finset (Fin 4)) ∪ {1} ∪ {2}) = 1 := by decide
    have e01 : ghzS (({0} : Finset (Fin 4)) ∪ {1}) = 1 := by decide
    have e02 : ghzS (({0} : Finset (Fin 4)) ∪ {2}) = 1 := by decide
    have e12 : ghzS (({1} : Finset (Fin 4)) ∪ {2}) = 1 := by decide
    simp only [ghzModel_S, e0, e1, e2, e012, e01, e02, e12, Nat.cast_one] at h
    norm_num at h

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
assert_no_sorry cardModel_arakiLieb
assert_no_sorry cut_submodular
assert_no_sorry cutEntropyVector_subadditivity
assert_no_sorry cutEntropyVector_strongSubadditivity
assert_no_sorry mmi_independent_of_sa_ssa
assert_no_sorry isHolographic_add
assert_no_sorry isHolographic_smul
assert_no_sorry isHolographic_conic_comb
assert_no_sorry mutualInfo_nonneg
assert_no_sorry tripartiteInfo_eq_mutualInfo
assert_no_sorry mmi_iff_tripartite_nonpos

#check (cardModel_isHolographic (Fin 3) : IsHolographic (cardModel (Fin 3)))

example : Subadditivity (cardModel (Fin 3)) :=
  (subadditivity_and_ssa_of_isHolographic (cardModel (Fin 3))
    (cardModel_isHolographic (Fin 3))).1

example : StrongSubadditivity (cardModel (Fin 3)) :=
  (subadditivity_and_ssa_of_isHolographic (cardModel (Fin 3))
    (cardModel_isHolographic (Fin 3))).2

end PhysProof.Targets.HolographicEntropyCone
