/- @dashboard
id: sparse_subframe
label: Sparse Subframe (J-space geometry)
phase: 9
difficulty: medium
blocks: global_workspace
blockedBy:
domain: information_theory
witness_level: intended
desc: In-house geometry of the "J-space" from Gurnee-Sofroniew-Lindsey et al. (Transformer Circuits, 2026-07-06) — a sparse subframe (union of nonnegative cones over ≤ k of a family of vectors), its distance function (Metric.infDist), the workspace pseudometric Δ_μ over a finite sample, the one-sided containment defect D_μ, and the selectivity possibility theorem (a component carrying an arbitrarily small share of the norm² can carry the entire linear readout). Zero sorrys, zero axioms.
relevance: The paper's Appendix "Formalization of the J-space" (Batson) defines the workspace of a language model as a union of k-dimensional polyhedral cones with a distance-function calculus. This module builds that calculus as genuine kernel-checked mathematics — vocabulary-extension monotonicity, 1-Lipschitz distance, containment-from-distance-dominance, pseudometric axioms for Δ_μ via a EuclideanSpace embedding — and proves the small-variance/full-readout dissociation the paper measures empirically (J-component ≈ 6-10% of variance yet determines verbal report).
diffRationale: Medium. The cone/frame definitions are elementary; the vocabulary-monotonicity needs Function.extend bookkeeping over Finset.sum_image; the Δ_μ pseudometric axioms come free after embedding distance profiles into EuclideanSpace ℝ; the selectivity theorem is a two-dimensional Pythagoras argument with an explicit t = |r|·√(1/ε) witness. Zero sorrys, zero axioms.
ref: Gurnee, Sofroniew, et al., "Verbalizable Representations Form a Global Workspace in Language Models", Transformer Circuits (2026-07-06), Appendix "Formalization of the J-space" (Batson)
url: https://transformer-circuits.pub/2026/workspace/index.html
links:
  - Verbalizable Representations Form a Global Workspace in Language Models | https://transformer-circuits.pub/2026/workspace/index.html | paper
  - Toy Models of Superposition (frames of features) | https://transformer-circuits.pub/2022/toy_model/index.html | paper
  - Global workspace theory (Baars/Dehaene) | https://en.wikipedia.org/wiki/Global_workspace_theory | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-12
-/

/- NARRATIVE
This module takes the one formally mathematical section of the Anthropic
global-workspace paper (Gurnee-Sofroniew-Lindsey et al., Transformer Circuits,
2026-07-06; formalization appendix by Batson) and builds it as genuine in-house
mathematics. The paper models a language model's "workspace" — the J-space — as
the set of activation vectors expressible as sparse nonnegative combinations of
at most k vectors from a token-indexed family (a "sparse subframe" of the
feature frame): geometrically, a union of polyhedral cones. We define
sparseCone and JSpace over any real inner-product space, prove the cone laws
(zero membership, nonnegative-scalar closure, monotonicity in both the support
set and the sparsity budget k), and prove the paper's vocabulary-extension
principle: embedding a token vocabulary into a larger one (the paper's
multi-token "template lens" extension) can only grow the J-space and hence only
shrink the distance function jDist — Lean's Metric.infDist. The paper's
workspace pseudometric Δ_μ (root-mean-square difference of distance functions
over a data distribution) is realized over a finite sample by embedding each
candidate workspace's distance profile as a point of EuclideanSpace ℝ, after
which symmetry, vanishing on the diagonal, and the triangle inequality are
inherited from the metric-space axioms rather than re-proved; the one-sided
containment defect D_μ (positive part of the distance excess) vanishes on
genuine containments and is dominated by Δ_μ. The module closes with the
selectivity dissociation the paper measures empirically (a concept's J-space
component carries ~6-10% of its variance yet drives verbal report): as a
possibility theorem, for every ε > 0 there is a state whose readout-aligned
component carries the full linear readout value while contributing at most ε
of the squared norm — variance share and causal share are independent
quantities, with an explicit x = r•u + (|r|√(1/ε))•w witness. Everything here
is kernel-checked with zero sorrys and zero axioms; what is NOT claimed is any
statement about actual transformer internals — that empirical content lives in
the paper, and its reception into PhysProof is the Metatheory/GlobalWorkspace
module's job.
-/

/- PLAIN
A library owns millions of books (the vocabulary), but a reading desk holds at
most twenty-five at once (the sparsity budget k). The "J-space" is every stack
of books you could possibly have open on the desk — mathematically, a union of
cones, one per choice of twenty-five books. This file proves the desk's
common-sense laws with kernel rigor: an empty desk is a valid desk; doubling
every open book keeps a valid desk; buying MORE books for the library can only
bring any given question CLOSER to something on the desk (vocabulary
monotonicity); and two desks are "close" if, question by question, they leave
you equally far from an answer (the Δ_μ pseudometric). The punchline theorem is
the dissociation: the one open book that answers your question can be a
vanishingly small fraction of the paper on the desk — a component carrying
under any ε of the total weight can still carry ALL of the readout.
confidence: 84
breaks: the desk metaphor undersells two things — cones allow fractional "amounts" of each book (nonnegative coefficients, not binary open/closed), and the readout theorem is about one linear functional, whereas the paper's verbal report aggregates many.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="64" x2="12" y2="22" stroke="var(--text2)"/>
  <line x1="40" y1="64" x2="30" y2="14" stroke="var(--text2)"/>
  <line x1="40" y1="64" x2="52" y2="16" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="64" x2="68" y2="30" stroke="var(--text2)"/>
  <path d="M30 14 Q41 8 52 16" stroke="var(--text2)" stroke-dasharray="2 3"/>
  <circle cx="63" cy="12" r="4" stroke="var(--amber)"/>
  <line x1="60" y1="15" x2="54.5" y2="20.5" stroke="var(--amber)" stroke-dasharray="2 2"/>
</svg>
-/

import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.MetricSpace.HausdorffDistance
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.InformationTheory.SparseSubframe

In-house formalization of the **J-space geometry** from *Verbalizable
Representations Form a Global Workspace in Language Models* (Gurnee, Sofroniew,
…, Lindsey; Transformer Circuits, 2026-07-06) — specifically the appendix
**"Formalization of the J-space"** (Batson), which is the paper's one formally
mathematical section.

## The paper's definitions, and where they land here

| Paper object | This module |
|--------------|-------------|
| J-lens vectors `v_1 … v_n` | an indexed family `v : ι → E` |
| cone on a support set `S`, `|S| = k` | `sparseCone v S` (nonneg combinations) |
| `𝓕 = ⋃_{|S|=k} cone S` | `JSpace v k` (budget `card ≤ k`; exact-`k` form recovered by `jSpace_eq_exact_union`) |
| `d_𝓕(x) = min_{y ∈ 𝓕} ‖x − y‖` | `jDist v k x = Metric.infDist x (JSpace v k)` |
| `Δ_μ(𝓕,𝓖) = ‖d_𝓕 − d_𝓖‖_{L²(μ)}` | `workspaceDelta μ F G` over a finite sample (see normalization note) |
| `D_μ(𝓕→𝓖) = ‖(d_𝓖 − d_𝓕)_+‖_{L²(μ)}` | `containmentDefect μ F G` |
| "growing a vocabulary generates a larger J-space" | `jSpace_mono_vocab` + `jDist_anti_vocab` |
| "𝓕 ⊆ 𝓖 means d_𝓖 ≤ d_𝓕 everywhere" | `jDist_anti_of_subset` (⟸) + `subset_closure_of_jDist_le` (⟹, up to closure) |
| J-component small in variance, decisive for report | `small_component_carries_full_report` |

## Conventions (and their honesty)

* **Budget `≤ k` vs. exactly `k`.** The paper unions over supports of size
  exactly `k`. Because zero coefficients are allowed, the two conventions agree
  whenever `k ≤ #vocabulary` — proved as `jSpace_eq_exact_union`, so nothing is
  smuggled by the more convenient `≤ k` definition.
* **Finite empirical sample.** The paper's `Δ_μ` integrates over a data
  distribution `μ`. We realize the uniform empirical case: a finite sample
  `μ : Finset E`, distance profiles embedded in `EuclideanSpace ℝ ↥μ`. This is
  the honest scope — no measure-theoretic claim is made; the pseudometric
  axioms (`workspaceDelta_comm/self/triangle`) are exactly the paper's, and the
  `1/√|μ|` normalization of the mean is a positive constant that preserves all
  three (recorded in `workspaceDelta_eq_sqrt_sum`'s docstring).
* **No transformer claims.** Every theorem here is about the abstract geometry.
  The paper's empirical findings (which computations route through the J-space
  of production models) are *received* — not proved — in
  `Foundations/Metatheory/GlobalWorkspace.lean`.
-/

namespace PhysProof.InformationTheory.SparseSubframe

open Metric Finset
open scoped InnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

section ConeGeometry

variable {ι κ : Type*}

/-! ## The sparse cones and the J-space -/

/-- The **nonnegative cone** on a finite support set `S` of the family `v`:
all combinations `∑ i ∈ S, c i • v i` with `c i ≥ 0` on `S`. The paper's
"cone spanned by nonnegative linear combinations of a particular choice of
`k` J-lens vectors" (Formalization appendix). -/
def sparseCone (v : ι → E) (S : Finset ι) : Set E :=
  {x | ∃ c : ι → ℝ, (∀ i ∈ S, 0 ≤ c i) ∧ x = ∑ i ∈ S, c i • v i}

/-- The **J-space** at sparsity budget `k`: the union of the nonnegative cones
over all supports of size at most `k`. This is the paper's
`𝓕 = ⋃_{|S| = k} cone(S)` in the `≤ k` convention; `jSpace_eq_exact_union`
below shows the two conventions coincide whenever `k` does not exceed the
vocabulary size, because zero coefficients are allowed. -/
def JSpace (v : ι → E) (k : ℕ) : Set E :=
  {x | ∃ S : Finset ι, S.card ≤ k ∧ x ∈ sparseCone v S}

/-- Membership unfold for `sparseCone` (definitional). -/
theorem mem_sparseCone {v : ι → E} {S : Finset ι} {x : E} :
    x ∈ sparseCone v S ↔
      ∃ c : ι → ℝ, (∀ i ∈ S, 0 ≤ c i) ∧ x = ∑ i ∈ S, c i • v i := Iff.rfl

/-- Membership unfold for `JSpace` (definitional). -/
theorem mem_jSpace {v : ι → E} {k : ℕ} {x : E} :
    x ∈ JSpace v k ↔ ∃ S : Finset ι, S.card ≤ k ∧ x ∈ sparseCone v S := Iff.rfl

/-- `0` lies in every sparse cone (take all coefficients `0`). -/
theorem zero_mem_sparseCone (v : ι → E) (S : Finset ι) :
    (0 : E) ∈ sparseCone v S :=
  ⟨fun _ => 0, fun _ _ => le_refl 0, by simp⟩

/-- `0` lies in every J-space (the empty support has size `0 ≤ k`). -/
theorem zero_mem_jSpace (v : ι → E) (k : ℕ) : (0 : E) ∈ JSpace v k :=
  ⟨∅, by simp, zero_mem_sparseCone v ∅⟩

/-- Every J-space is nonempty — the fact that licenses every
`Metric.infDist` manipulation below. -/
theorem jSpace_nonempty (v : ι → E) (k : ℕ) : (JSpace v k).Nonempty :=
  ⟨0, zero_mem_jSpace v k⟩

/-- Enlarging the support set enlarges the cone (pad with zero
coefficients). -/
theorem sparseCone_mono {v : ι → E} {S T : Finset ι} (hST : S ⊆ T) :
    sparseCone v S ⊆ sparseCone v T := by
  classical
  rintro x ⟨c, hc, rfl⟩
  refine ⟨fun i => if i ∈ S then c i else 0, ?_, ?_⟩
  · intro i _
    by_cases hi : i ∈ S
    · simpa [hi] using hc i hi
    · simp [hi]
  · rw [← Finset.sum_subset hST (fun i _ hiS => by simp [hiS])]
    exact Finset.sum_congr rfl fun i hi => by simp [hi]

/-- The J-space is monotone in the sparsity budget: a desk that holds `k'`
books holds every stack a `k`-book desk holds (`k ≤ k'`). -/
theorem jSpace_mono_k (v : ι → E) {k k' : ℕ} (h : k ≤ k') :
    JSpace v k ⊆ JSpace v k' :=
  fun _ ⟨S, hS, hx⟩ => ⟨S, hS.trans h, hx⟩

/-- Each sparse cone is a **cone**: closed under nonnegative scaling. -/
theorem smul_mem_sparseCone {v : ι → E} {S : Finset ι} {x : E}
    (hx : x ∈ sparseCone v S) {t : ℝ} (ht : 0 ≤ t) :
    t • x ∈ sparseCone v S := by
  obtain ⟨c, hc, rfl⟩ := hx
  refine ⟨fun i => t * c i, fun i hi => mul_nonneg ht (hc i hi), ?_⟩
  rw [Finset.smul_sum]
  exact Finset.sum_congr rfl fun i _ => by simp [smul_smul]

/-- The J-space is a cone: `x ∈ 𝓕 → t ≥ 0 → t • x ∈ 𝓕`. Geometrically the
paper's "union of k-dimensional polyhedral cones" is itself a cone. -/
theorem smul_mem_jSpace {v : ι → E} {k : ℕ} {x : E}
    (hx : x ∈ JSpace v k) {t : ℝ} (ht : 0 ≤ t) :
    t • x ∈ JSpace v k := by
  obtain ⟨S, hS, hxS⟩ := hx
  exact ⟨S, hS, smul_mem_sparseCone hxS ht⟩

/-- Every generator with a nonnegative scalar lies in the J-space once the
budget admits a single book (`1 ≤ k`). -/
theorem smul_single_mem_jSpace (v : ι → E) {k : ℕ} (hk : 1 ≤ k) (i : ι)
    {t : ℝ} (ht : 0 ≤ t) : t • v i ∈ JSpace v k := by
  classical
  refine ⟨{i}, by simpa using hk, fun j => if j = i then t else 0, ?_, ?_⟩
  · intro j hj
    rcases Finset.mem_singleton.mp hj with rfl
    simp [ht]
  · simp

/-- **`≤ k` and exact-`k` conventions agree** whenever the vocabulary has at
least `k` symbols: because zero coefficients are allowed, any support of size
`< k` pads to one of size exactly `k`. This discharges the definitional choice
against the paper's `⋃_{|S| = k}`. -/
theorem jSpace_eq_exact_union [Fintype ι] (v : ι → E) {k : ℕ}
    (hk : k ≤ Fintype.card ι) :
    JSpace v k = {x | ∃ S : Finset ι, S.card = k ∧ x ∈ sparseCone v S} := by
  ext x
  constructor
  · rintro ⟨S, hSk, hxS⟩
    obtain ⟨T, hST, hT⟩ := Finset.exists_superset_card_eq hSk hk
    exact ⟨T, hT, sparseCone_mono hST hxS⟩
  · rintro ⟨S, hSk, hxS⟩
    exact ⟨S, le_of_eq hSk, hxS⟩

/-! ## Vocabulary extension — the paper's multi-token enlargement

"Under this notion, growing a vocabulary by e.g. adding J-lens vectors for
multi-token phrases generates a strictly larger J-space" (Formalization
appendix). The inclusion half is a theorem; strictness depends on the vectors
added, so it is (honestly) not claimed in the abstract setting. -/

/-- **Vocabulary-extension monotonicity.** If the family `w : κ → E` extends
`v : ι → E` along an injection `g` (`w ∘ g = v` — every old token keeps its
vector), the J-space can only grow. This is the paper's template-lens/oracle-
lens enlargement: adding multi-token phrase vectors never loses expressible
workspace states. -/
theorem jSpace_mono_vocab {v : ι → E} {w : κ → E} {g : ι → κ}
    (hg : Function.Injective g) (hvw : ∀ i, w (g i) = v i) (k : ℕ) :
    JSpace v k ⊆ JSpace w k := by
  classical
  rintro x ⟨S, hSk, c, hc, rfl⟩
  refine ⟨S.image g, ?_, Function.extend g c (fun _ => 0), ?_, ?_⟩
  · exact (Finset.card_image_of_injective S hg).le.trans hSk
  · intro j hj
    obtain ⟨i, hiS, rfl⟩ := Finset.mem_image.mp hj
    rw [hg.extend_apply]
    exact hc i hiS
  · rw [Finset.sum_image (fun i _ j _ h => hg h)]
    exact Finset.sum_congr rfl fun i hi => by rw [hg.extend_apply, hvw]

/-! ## The distance function `d_𝓕` -/

/-- The paper's `d_𝓕(x)`: Euclidean distance from `x` to the nearest point of
the J-space. Realized by Mathlib's `Metric.infDist`, so the whole
`infDist` calculus applies. -/
noncomputable def jDist (v : ι → E) (k : ℕ) (x : E) : ℝ :=
  Metric.infDist x (JSpace v k)

theorem jDist_nonneg (v : ι → E) (k : ℕ) (x : E) : 0 ≤ jDist v k x :=
  Metric.infDist_nonneg

/-- Points of the J-space are at distance zero. -/
theorem jDist_eq_zero_of_mem {v : ι → E} {k : ℕ} {x : E}
    (hx : x ∈ JSpace v k) : jDist v k x = 0 :=
  Metric.infDist_zero_of_mem hx

/-- **Containment shrinks distance** — the forward half of the paper's
"`𝓕 ⊆ 𝓖` means `𝓖` approximates at least as well everywhere:
`d_𝓖(x) ≤ d_𝓕(x)` for all `x`". Stated for arbitrary vocabularies and
budgets so it covers both enlargement axes at once. -/
theorem jDist_anti_of_subset {v : ι → E} {w : κ → E} {k k' : ℕ}
    (h : JSpace v k ⊆ JSpace w k') (x : E) :
    jDist w k' x ≤ jDist v k x :=
  Metric.infDist_le_infDist_of_subset h (jSpace_nonempty v k)

/-- Vocabulary extension can only shrink the distance function. -/
theorem jDist_anti_vocab {v : ι → E} {w : κ → E} {g : ι → κ}
    (hg : Function.Injective g) (hvw : ∀ i, w (g i) = v i) (k : ℕ) (x : E) :
    jDist w k x ≤ jDist v k x :=
  jDist_anti_of_subset (jSpace_mono_vocab hg hvw k) x

/-- A larger sparsity budget can only shrink the distance function. -/
theorem jDist_anti_k (v : ι → E) {k k' : ℕ} (h : k ≤ k') (x : E) :
    jDist v k' x ≤ jDist v k x :=
  jDist_anti_of_subset (jSpace_mono_k v h) x

/-- `d_𝓕` is 1-Lipschitz: nearby activations have nearby workspace
distances. (The paper uses `d_𝓕` as a proxy object for the workspace itself;
this is the continuity that makes that proxy stable.) -/
theorem jDist_lipschitz (v : ι → E) (k : ℕ) :
    LipschitzWith 1 (jDist v k) :=
  Metric.lipschitz_infDist_pt (JSpace v k)

/-- **Distance dominance recovers containment, up to closure** — the reverse
half of the paper's distance-function reading of `⊆`. If `𝓖`'s distance
function is everywhere below `𝓕`'s, then `𝓕` is contained in the closure of
`𝓖`. (Closure is the honest price of working with distance functions; the
paper's cones are closed in finite dimension, but this module does not need —
and therefore does not claim — that fact.) -/
theorem subset_closure_of_jDist_le {v : ι → E} {w : κ → E} {k k' : ℕ}
    (h : ∀ x, jDist w k' x ≤ jDist v k x) :
    JSpace v k ⊆ closure (JSpace w k') := by
  intro x hx
  have h0 : jDist w k' x = 0 :=
    le_antisymm (by simpa [jDist_eq_zero_of_mem hx] using h x) (jDist_nonneg w k' x)
  exact (Metric.mem_closure_iff_infDist_zero (jSpace_nonempty w k')).mpr h0

end ConeGeometry

/-! ## The workspace pseudometric `Δ_μ` over a finite sample

The paper: `Δ_μ(𝓕,𝓖) = (𝔼_{x∼μ}[(d_𝓕(x) − d_𝓖(x))²])^{1/2}` — "two workspace
candidates are close if they assign nearly the same approximation error to the
activations the model actually produces — even if their sets of vectors are
disjoint." Over a finite sample the mean differs from the plain sum by the
positive constant `1/√|μ|`, which preserves symmetry, the diagonal, and the
triangle inequality; we realize the sum form and record the constant. -/

/-- The **distance profile** of a candidate workspace `F` over a finite
sample `μ`: the vector of distances `(infDist x F)_{x ∈ μ}`, as a point of
`EuclideanSpace ℝ ↥μ`. Embedding profiles this way makes `Δ_μ` a genuine
metric-space distance, so its pseudometric axioms are inherited, not
re-proved. -/
noncomputable def distProfile (μ : Finset E) (F : Set E) :
    EuclideanSpace ℝ {x // x ∈ μ} :=
  WithLp.toLp 2 fun x => Metric.infDist x.1 F

/-- The paper's `Δ_μ` (unnormalized sum form) between two candidate
workspaces: the Euclidean distance between their distance profiles. -/
noncomputable def workspaceDelta (μ : Finset E) (F G : Set E) : ℝ :=
  dist (distProfile μ F) (distProfile μ G)

/-- `Δ_μ` in the paper's explicit form: the square root of the summed squared
differences of the two distance functions over the sample. (The paper's
expectation form is this divided by `√|μ|`; a positive constant, so every
pseudometric law below transfers verbatim.) -/
theorem workspaceDelta_eq_sqrt_sum (μ : Finset E) (F G : Set E) :
    workspaceDelta μ F G =
      Real.sqrt (∑ x ∈ μ.attach, (Metric.infDist x.1 F - Metric.infDist x.1 G) ^ 2) := by
  unfold workspaceDelta
  rw [EuclideanSpace.dist_eq, Finset.univ_eq_attach]
  congr 1
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [Real.dist_eq, sq_abs]
  rfl

/-- `Δ_μ` is symmetric. -/
theorem workspaceDelta_comm (μ : Finset E) (F G : Set E) :
    workspaceDelta μ F G = workspaceDelta μ G F :=
  dist_comm _ _

/-- `Δ_μ` vanishes on the diagonal. -/
theorem workspaceDelta_self (μ : Finset E) (F : Set E) :
    workspaceDelta μ F F = 0 :=
  dist_self _

/-- `Δ_μ` is nonnegative. -/
theorem workspaceDelta_nonneg (μ : Finset E) (F G : Set E) :
    0 ≤ workspaceDelta μ F G :=
  dist_nonneg

/-- **The triangle inequality for `Δ_μ`** — the substantive pseudometric law,
inherited from `EuclideanSpace` through the profile embedding. With
`workspaceDelta_comm/self` this makes the space of candidate workspaces a
pseudometric space under `Δ_μ`, which is what the paper needs for "two
sequences of workspace candidates converge to the same object". -/
theorem workspaceDelta_triangle (μ : Finset E) (F G H : Set E) :
    workspaceDelta μ F H ≤ workspaceDelta μ F G + workspaceDelta μ G H :=
  dist_triangle _ _ _

/-- Identical workspaces are `Δ_μ`-indistinguishable, but the converse fails
by design (the paper: candidates can be close "even if their sets of vectors
are disjoint") — `Δ_μ` is a pseudometric, not a metric. Concretely: over the
empty sample every pair of workspaces is at `Δ`-distance 0. -/
theorem workspaceDelta_pseudo (F G : Set E) :
    workspaceDelta (∅ : Finset E) F G = 0 := by
  rw [workspaceDelta_eq_sqrt_sum]
  simp

/-! ## The one-sided containment defect `D_μ`

The paper: `D_μ(𝓕 → 𝓖) = ‖(d_𝓖 − d_𝓕)_+‖_{L²(μ)}` "measures only the
violations" of the containment reading `d_𝓖 ≤ d_𝓕`. -/

/-- The **containment defect** `D_μ(F → G)`: the `L²`-size, over the sample,
of the positive part of `d_G − d_F`. Zero iff (on the sample) `G`
approximates at least as well as `F` everywhere. -/
noncomputable def containmentDefect (μ : Finset E) (F G : Set E) : ℝ :=
  Real.sqrt (∑ x ∈ μ.attach, max (Metric.infDist x.1 G - Metric.infDist x.1 F) 0 ^ 2)

/-- Genuine containment has zero defect: if `F ⊆ G` (with `F` nonempty so
distances compare), then `D_μ(F → G) = 0` on every sample. The quantitative
form of "exactly, `𝓕 ⊆ 𝓖` means `𝓖` approximates at least as well
everywhere." -/
theorem containmentDefect_eq_zero_of_subset (μ : Finset E) {F G : Set E}
    (hFG : F ⊆ G) (hF : F.Nonempty) :
    containmentDefect μ F G = 0 := by
  unfold containmentDefect
  have hzero : ∀ x ∈ μ.attach,
      max (Metric.infDist x.1 G - Metric.infDist x.1 F) 0 ^ 2 = 0 := by
    intro x _
    have hle : Metric.infDist x.1 G ≤ Metric.infDist x.1 F :=
      Metric.infDist_le_infDist_of_subset hFG hF
    have : max (Metric.infDist x.1 G - Metric.infDist x.1 F) 0 = 0 :=
      max_eq_right (sub_nonpos.mpr hle)
    rw [this]
    ring
  rw [Finset.sum_congr rfl hzero]
  simp

/-- The defect is dominated by the full pseudometric: `D_μ ≤ Δ_μ`
(term-by-term, `(t)_+² ≤ t²`). Checking one-sided containment is never harder
than checking two-sided closeness. -/
theorem containmentDefect_le_workspaceDelta (μ : Finset E) (F G : Set E) :
    containmentDefect μ F G ≤ workspaceDelta μ F G := by
  unfold containmentDefect
  rw [workspaceDelta_eq_sqrt_sum]
  apply Real.sqrt_le_sqrt
  refine Finset.sum_le_sum fun x _ => ?_
  rcases le_or_gt (Metric.infDist x.1 G - Metric.infDist x.1 F) 0 with h | h
  · rw [max_eq_right h]
    simpa using sq_nonneg (Metric.infDist x.1 F - Metric.infDist x.1 G)
  · rw [max_eq_left h.le]
    exact le_of_eq (by ring)

/-! ## Selectivity: a small component can carry the whole readout

The paper measures (Fig. 8): a concept's J-space component carries a median
6–7% of the concept vector's variance, yet drives verbal report, while the
93% remainder drives almost nothing. The theorems below prove the abstract
possibility behind that dissociation: **norm-share and readout-share are
independent quantities**. No claim about actual transformers is made here —
the paper supplies the empirical instance; this is the geometry that makes
the instance coherent. -/

/-- The linear readout `⟪u, ·⟫` sees only the `u`-component: subtracting the
projection annihilates the readout. (The paper's "non-J-space component
produces few reports": the readout functional is blind to the orthogonal
remainder.) -/
theorem readout_blind_to_residual (u x : E) (hu : ‖u‖ = 1) :
    ⟪u, x - ⟪u, x⟫_ℝ • u⟫_ℝ = 0 := by
  rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hu]
  ring

/-- The readout of the `u`-component equals the readout of the whole state:
`⟪u, ⟪u,x⟫ • u⟫ = ⟪u, x⟫` for unit `u`. Together with
`readout_blind_to_residual` this is the toy-model form of "what little effect
the non-J-space component has on the report is itself mediated by the
J-space". -/
theorem readout_determined_by_component (u x : E) (hu : ‖u‖ = 1) :
    ⟪u, ⟪u, x⟫_ℝ • u⟫_ℝ = ⟪u, x⟫_ℝ := by
  rw [real_inner_smul_right, real_inner_self_eq_norm_sq, hu]
  ring

/-- **Selectivity possibility theorem.** For any unit readout direction `u`,
any orthogonal unit direction `w`, any target report value `r`, and any
`ε > 0`, there is a state `x` whose `u`-component carries the **entire**
readout (`⟪u,x⟫ = r`, residual invisible) while carrying **at most `ε`** of
the squared norm: `‖⟪u,x⟫ • u‖² ≤ ε ‖x‖²`.

Witness: `x = r • u + (|r| √(1/ε)) • w` — Pythagoras gives
`‖x‖² = r² + r²/ε ≥ r²/ε`, so the `u`-component's share is at most `ε`.

This is the paper's Figure-8 dissociation (J-component ≈ 6–7% of variance yet
determines verbal report) as a kernel-checked in-principle fact: a
representational medium can be arbitrarily small in variance and still carry
all of the report. -/
theorem small_component_carries_full_report
    (u w : E) (hu : ‖u‖ = 1) (hw : ‖w‖ = 1) (huw : ⟪u, w⟫_ℝ = 0)
    (r : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∃ x : E,
      ⟪u, x⟫_ℝ = r ∧
      ⟪u, x - r • u⟫_ℝ = 0 ∧
      ‖r • u‖ ^ 2 ≤ ε * ‖x‖ ^ 2 := by
  set t : ℝ := |r| * Real.sqrt (1 / ε) with ht
  refine ⟨r • u + t • w, ?_, ?_, ?_⟩
  · -- the readout is exactly r
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, hu, huw]
    ring
  · -- the residual t • w is invisible to the readout
    rw [add_sub_cancel_left, real_inner_smul_right, huw]
    ring
  · -- the u-component's squared norm is at most ε of the total
    have hortho : ⟪r • u, t • w⟫_ℝ = 0 := by
      rw [real_inner_smul_left, real_inner_smul_right, huw]
      ring
    have hpyth : ‖r • u + t • w‖ ^ 2 = ‖r • u‖ ^ 2 + ‖t • w‖ ^ 2 := by
      rw [norm_add_sq_real, hortho]
      ring
    have hru : ‖r • u‖ ^ 2 = r ^ 2 := by
      rw [norm_smul, hu, mul_one, Real.norm_eq_abs, sq_abs]
    have htw : ‖t • w‖ ^ 2 = r ^ 2 * (1 / ε) := by
      rw [norm_smul, hw, mul_one, Real.norm_eq_abs, ht, abs_mul, abs_abs,
        abs_of_nonneg (Real.sqrt_nonneg _), mul_pow,
        Real.sq_sqrt (by positivity : (0:ℝ) ≤ 1 / ε), sq_abs]
    rw [hpyth, hru, htw, mul_add]
    have hcancel : ε * (r ^ 2 * (1 / ε)) = r ^ 2 := by
      field_simp
    rw [hcancel]
    nlinarith [mul_nonneg hε.le (sq_nonneg r)]

/-- **Readout blindspot.** If some nonzero direction `w` is orthogonal to the
readout `u`, then distinct states share identical readouts: the readout map
is not injective. This is the mathematical fact under the paper's
selectivity/auditing caveat — computations (and in principle, misaligned
cognition) can differ in state while being invisible to any fixed readout;
the paper's "sufficiently automatic computations can proceed beneath it." -/
theorem readout_blindspot (u w : E) (hw : w ≠ 0) (huw : ⟪u, w⟫_ℝ = 0) :
    ∃ x y : E, x ≠ y ∧ ⟪u, x⟫_ℝ = ⟪u, y⟫_ℝ :=
  ⟨w, 0, hw, by simp [huw]⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check @sparseCone
#check @JSpace
#check @jDist
#check @workspaceDelta_triangle
#check @small_component_carries_full_report

section Tests

/-- Concrete plane: the standard basis vectors of `EuclideanSpace ℝ (Fin 2)`
as a two-token vocabulary. -/
noncomputable def planeVocab : Fin 2 → EuclideanSpace ℝ (Fin 2) :=
  fun i => EuclideanSpace.single i (1 : ℝ)

/-- The first basis vector lies in the plane's J-space at budget 1. -/
example : planeVocab 0 ∈ JSpace planeVocab 1 := by
  simpa using smul_single_mem_jSpace planeVocab le_rfl 0 (zero_le_one (α := ℝ))

/-- Budget monotonicity on the plane: the `k = 1` J-space sits inside `k = 2`. -/
example : JSpace planeVocab 1 ⊆ JSpace planeVocab 2 :=
  jSpace_mono_k planeVocab (by norm_num)

/-- Zero-defect self-containment on any finite sample of the plane. -/
example (μ : Finset (EuclideanSpace ℝ (Fin 2))) :
    containmentDefect μ (JSpace planeVocab 1) (JSpace planeVocab 1) = 0 :=
  containmentDefect_eq_zero_of_subset μ (subset_refl _) (jSpace_nonempty _ _)

end Tests

end PhysProof.InformationTheory.SparseSubframe

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.InformationTheory.SparseSubframe
assert_no_sorry jSpace_mono_vocab
assert_no_sorry jDist_anti_vocab
assert_no_sorry subset_closure_of_jDist_le
assert_no_sorry workspaceDelta_triangle
assert_no_sorry containmentDefect_eq_zero_of_subset
assert_no_sorry containmentDefect_le_workspaceDelta
assert_no_sorry small_component_carries_full_report
assert_no_sorry readout_blindspot
assert_pure_kernel jSpace_mono_vocab
assert_pure_kernel jDist_anti_vocab
assert_pure_kernel subset_closure_of_jDist_le
assert_pure_kernel workspaceDelta_triangle
assert_pure_kernel containmentDefect_eq_zero_of_subset
assert_pure_kernel containmentDefect_le_workspaceDelta
assert_pure_kernel small_component_carries_full_report
assert_pure_kernel readout_blindspot
end PhysProof.InformationTheory.SparseSubframe
-- ============================================================
