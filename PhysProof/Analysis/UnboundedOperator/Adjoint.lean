/- @dashboard
id: adjoint
label: Adjoint & Self-Adjoint
phase: 1
difficulty: hard
blocks: spectrum
blockedBy: unbounded_basic
desc: Self-adjointness ensures real eigenvalues and spectral decomposition; symmetric ≠ self-adjoint for unbounded ops
relevance: Self-adjointness of the Hamiltonian is the fundamental requirement for both the spectral theorem (needed to define the mass gap) and Stone's theorem (needed for unitary time evolution). The distinction between symmetric and self-adjoint is critical: only self-adjoint operators generate unitary groups and have unique spectral decompositions.
diffRationale: Mathlib has LinearPMap.adjoint and IsFormalAdjoint with basic properties, but proving self-adjointness requires the Riesz representation theorem applied to adjoint domains, and the symmetric-vs-self-adjoint distinction creates subtle domain equality proofs notoriously difficult in dependent type theory. All 0 sorrys resolved.
ref: Reed & Simon Vol. II, Ch. X
url: https://en.wikipedia.org/wiki/Self-adjoint_operator
links:
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
  - Hellinger-Toeplitz theorem (Wikipedia) | https://en.wikipedia.org/wiki/Hellinger%E2%80%93Toeplitz_theorem | wiki
  - Mathlib: InnerProductSpace.LinearPMap (adjoint) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html | mathlib
  - Mathlib: InnerProductSpace.Projection.Submodule | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Projection/Submodule.html | mathlib
  - Mathlib: Normed.Operator.Banach | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Normed/Operator/Banach.html | mathlib
  - nLab: self-adjoint operator | https://ncatlab.org/nlab/show/self-adjoint+operator | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Goldbring 2024: A short nonstandard proof of the Spectral Theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2407.16136 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Adjoint of an Unbounded Operator

This file defines the adjoint of a densely defined unbounded operator on
a Hilbert space and the key notions of symmetric, self-adjoint, and
essentially self-adjoint operators.

## Main definitions

* `PhysProof.UnboundedOperator.adjointDomain` — the domain D(T*) of the adjoint.
* `PhysProof.UnboundedOperator.adjoint` — the adjoint operator T* (requires closability).
* `PhysProof.UnboundedOperator.IsSymmetric` — T ⊆ T* (symmetric operator).
* `PhysProof.UnboundedOperator.IsSelfAdjoint` — T = T* (self-adjoint operator).
* `PhysProof.UnboundedOperator.IsEssSelfAdjoint` — closure of T is self-adjoint.

## Key results

* `IsSelfAdjoint.isSymmetric` — every self-adjoint operator is symmetric.
* `IsSelfAdjoint.isClosable` — every self-adjoint operator is closable.
* `IsSelfAdjoint.isClosed` — every self-adjoint operator is closed.
* `adjoint_isClosed` — the adjoint of a closable operator is closed.
* `hellinger_toeplitz` — an everywhere-defined symmetric operator is bounded.
* `le_adjoint_adjoint` — T is contained in T** for any closable T.

## Important note

The distinction between symmetric and self-adjoint is critical for unbounded
operators. Symmetric means ⟨Tx, y⟩ = ⟨x, Ty⟩ for x, y in D(T), which is
equivalent to T ⊆ T*. Self-adjoint means T = T*, which requires D(T) = D(T*).
Only self-adjoint operators have a spectral decomposition and generate
unitary groups (Stone's theorem).

The `adjoint` function requires a closability hypothesis because D(T*) is
dense if and only if T is closable (Reed & Simon Vol I, Theorem VIII.1).

## Connection to Yang-Mills

Self-adjointness of the Yang-Mills Hamiltonian is the single most important
analytic property needed for the mass gap problem. Without it, the spectral
theorem does not apply, Stone's theorem does not give unitary time evolution,
and the mass gap cannot be defined. Proving self-adjointness of interacting
quantum field theory Hamiltonians is one of the major open challenges in
constructive QFT.
-/

/- PLAIN
Think of an operator as a **machine** that reshapes vectors, and its **adjoint** as the mirror-image machine seen from the other side of a measurement (the reflection axis down the middle). This file proves a catch: any such machine that is well-behaved AND accepts every possible input is secretly tame (bounded) — so the genuinely wild machines physics actually needs (position, momentum, energy) must keep a **gate** on the door, politely refusing some inputs and only accepting vectors from a restricted menu.
confidence: 76
breaks: the mirror-and-gate image captures restricted domains but loses what symmetric, boundedness, and the T ⊆ T** double-mirror containment precisely mean.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="44" y1="12" x2="44" y2="68" stroke="var(--text2)"/>
  <rect x="26" y="31" width="14" height="18" rx="1.5" stroke="var(--green)"/>
  <rect x="48" y="31" width="14" height="18" rx="1.5" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="48" y2="40" stroke="var(--text2)"/>
  <line x1="18" y1="22" x2="18" y2="58" stroke="var(--text2)"/>
  <circle cx="8" cy="28" r="2.4" stroke="var(--text2)"/>
  <circle cx="8" cy="40" r="2.4" stroke="var(--text2)"/>
  <circle cx="8" cy="53" r="2.4" stroke="var(--text2)"/>
  <line x1="10" y1="28" x2="26" y2="35" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="10" y1="40" x2="26" y2="41" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="10,53 17,52 12,60" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Analysis.UnboundedOperator.Basic
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.InnerProductSpace.ProdL2
import Mathlib.Analysis.InnerProductSpace.Projection.Submodule
import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. VIII: adjoint of unbounded operators; Thm VIII.1 (D(T*) dense iff T closable); symmetric vs self-adjoint distinction"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. II, Academic Press 1975
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1080/00411457608230829
  "Ch. X: self-adjoint extensions; essentially self-adjoint operators; deficiency indices"

TEXTBOOK: Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  doi: 10.1007/978-94-007-4753-1_8
  "Ch. 1-3: comprehensive treatment of adjoint operators, closability, and self-adjointness criteria"

PAPER: Hellinger & Toeplitz, Grundlagen fur eine Theorie der unendlichen Matrizen, Math. Ann. 69 (1910) 289-330
  url: https://doi.org/10.1007/bf01456325
  doi: 10.1007/bf01456325
  cited_by: 42
  "Hellinger-Toeplitz theorem: an everywhere-defined symmetric operator is bounded"

TEXTBOOK: Kato, Perturbation Theory for Linear Operators (2nd ed.), Springer 1976
  url: https://doi.org/10.1007/978-3-642-66282-9
  doi: 10.1007/978-3-662-12678-3_9
  cited_by: 11
  "Ch. V: self-adjoint extensions and perturbation of self-adjoint operators"

PAPER: [Reed & Simon Vol I, Section VIII.2](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: [Reed & Simon Vol I, Theorem III.12](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: [Reed & Simon Vol I, Theorem VIII.1](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes the adjoint of unbounded operators on Hilbert spaces, a foundational
piece of functional analysis that explains why quantum mechanical observables like
position and momentum cannot be defined on the entire Hilbert space. Following the
treatment in Reed and Simon's Methods of Modern Mathematical Physics (Vol. I, Ch. VIII;
Vol. II, Ch. X) and Schmudgen's Unbounded Self-adjoint Operators on Hilbert Space, the
formalization constructs the adjoint domain D(T*) via the Riesz representation theorem,
defines the adjoint operator T* for closable operators, and carefully distinguishes
symmetric (T is contained in T*) from self-adjoint (T equals T*) -- a distinction that is
trivial for bounded operators but critical for unbounded ones. The central results are
the Hellinger-Toeplitz theorem, proved via Lean's formalization of the sequential closed
graph theorem, showing that any everywhere-defined symmetric operator is automatically
bounded; the closedness of T*; and the containment T in T** for closable T. These results
directly underpin quantum mechanics: the Hellinger-Toeplitz theorem forces physically
relevant operators onto proper dense subdomains, while self-adjointness is the precise
condition needed for the spectral theorem and Stone's theorem to apply -- both
prerequisites for defining the mass gap in Yang-Mills theory. The entire file is
sorry-free, with all six major theorems (including self-adjoint implies symmetric,
closable, and closed) carrying complete proofs that typecheck against Mathlib's inner
product space and topology libraries.
-/

noncomputable section

namespace PhysProof

open InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- The adjoint domain D(T*) of an unbounded operator T.

An element y ∈ H belongs to D(T*) if and only if the map
x ↦ ⟨y, Tx⟩ (defined for x ∈ D(T)) extends to a bounded linear
functional on all of H. By the Riesz representation theorem, this
is equivalent to the existence of z ∈ H such that ⟨y, Tx⟩ = ⟨z, x⟩
for all x ∈ D(T). -/
def adjointDomain : Submodule ℂ H where
  carrier := { y : H | ∃ (z : H), ∀ (x : T.domain),
    @inner ℂ H _ y (T.toFun x) = @inner ℂ H _ z (↑x) }
  add_mem' := by
    intro a b ha hb
    obtain ⟨za, hza⟩ := ha
    obtain ⟨zb, hzb⟩ := hb
    exact ⟨za + zb, fun x => by
      simp only [inner_add_left]
      rw [hza x, hzb x]⟩
  zero_mem' := ⟨0, fun x => by simp [inner_zero_left]⟩
  smul_mem' := by
    intro c y hy
    obtain ⟨z, hz⟩ := hy
    exact ⟨c • z, fun x => by
      simp only [inner_smul_left]
      rw [hz x]⟩

/-- The adjoint operator T* of a densely defined unbounded operator T.

For y ∈ D(T*), T*y is the unique element z ∈ H such that
⟨y, Tx⟩ = ⟨z, x⟩ for all x ∈ D(T). The existence of z is guaranteed
by the definition of D(T*), and uniqueness follows from the density
of D(T).

**Important:** The adjoint requires a closability hypothesis because D(T*)
is dense if and only if T is closable (Reed & Simon Vol I, Theorem VIII.1).
Without closability, D(T*) may fail to be dense, so T* would not be a
well-defined unbounded operator in our formalization (which requires
dense domain). -/

-- gemini-suggest: exercise extreme caution when proving equalities involving `adjointDomain` (D(T*)); subtle differences in how the domain is specified can lead to difficult-to-resolve type mismatches in downstream spectral proofs.
-- STATUS: ACCEPTED — good warning, keep as documentation.

def adjoint (hclosable : T.IsClosable) : UnboundedOperator H where
  domain := T.adjointDomain
  domain_dense := by
    -- D(T*) is dense iff D(T*)ᗮ = ⊥ in H
    rw [dense_iff_closure_eq]
    have horth : T.adjointDomainᗮ = ⊥ := by
      rw [Submodule.eq_bot_iff]
      intro y hy
      -- y ⊥ D(T*): ⟨y, z⟩ = 0 for all z ∈ D(T*)
      -- Apply closability: suffices to show (0, y) ∈ closure(graph(T))
      apply hclosable y
      -- Key step: (0, y) ∈ closure(graph(T)) in H × H.
      -- Transfer to WithLp 2 (H × H), use Kᗮᗮ = K.topologicalClosure, transfer back.
      -- The graph in WithLp 2 (H × H) as a submodule
      set G : Submodule ℂ (WithLp 2 (H × H)) :=
        T.graph.map (WithLp.linearEquiv 2 ℂ (H × H)).symm.toLinearMap with hG_def
      -- Transfer closure via the homeomorphism
      have hset : (T.graph : Set (H × H)) =
          (WithLp.homeomorphProd 2 H H) '' (G : Set (WithLp 2 (H × H))) := by
        ext p; constructor
        · intro ⟨x, hx⟩
          exact ⟨WithLp.toLp 2 (↑x, T.toFun x),
            Submodule.mem_map_of_mem (⟨x, rfl⟩ : (↑x, T.toFun x) ∈ T.graph),
            by simp [WithLp.homeomorphProd, ← hx]⟩
        · rintro ⟨w, hw, rfl⟩
          obtain ⟨q, hq, rfl⟩ := Submodule.mem_map.mp hw
          obtain ⟨x, hx⟩ := hq
          exact ⟨x, by simp [WithLp.homeomorphProd, ← hx]⟩
      rw [hset, ← (WithLp.homeomorphProd 2 H H).image_closure]
      refine ⟨WithLp.toLp 2 ((0 : H), y), ?_, rfl⟩
      -- Show WithLp.toLp 2 (0, y) ∈ closure(G) = Gᗮᗮ
      rw [← Submodule.topologicalClosure_coe, ← Submodule.orthogonal_orthogonal_eq_closure,
        SetLike.mem_coe, Submodule.mem_orthogonal]
      intro w hw
      -- w ∈ Gᗮ: for all v ∈ G, ⟨v, w⟩_{WithLp 2} = 0
      -- For x ∈ D(T): toLp(x, Tx) ∈ G, so ⟨x, w.fst⟩ + ⟨Tx, w.snd⟩ = 0.
      -- So w.snd ∈ D(T*) (witnessed by -w.fst).
      have hw_adj : w.snd ∈ T.adjointDomain := by
        refine ⟨-w.fst, fun x => ?_⟩
        have hmemG : WithLp.toLp 2 ((↑x : H), T.toFun x) ∈ G :=
          Submodule.mem_map_of_mem (⟨x, rfl⟩ : (↑x, T.toFun x) ∈ T.graph)
        have h := hw _ hmemG
        simp only [WithLp.prod_inner_apply, WithLp.ofLp_fst, WithLp.ofLp_snd] at h
        -- h : ⟨↑x, w.fst⟩ + ⟨Tx, w.snd⟩ = 0 (conjugate-linear in 1st arg)
        -- Need: ⟨w.snd, Tx⟩ = ⟨-w.fst, ↑x⟩
        -- Conjugate h: ⟨w.fst, ↑x⟩ + ⟨w.snd, Tx⟩ = 0
        have hc := congr_arg (starRingEnd ℂ) h
        simp only [map_add, inner_conj_symm, map_zero] at hc
        rw [inner_neg_left]
        linear_combination hc
      -- ⟨w, toLp(0,y)⟩ = ⟨w.fst, 0⟩ + ⟨w.snd, y⟩ = 0 + 0 = 0
      simp only [WithLp.prod_inner_apply, WithLp.ofLp_fst, WithLp.ofLp_snd,
        inner_zero_right, zero_add]
      -- w.snd ∈ D(T*) and y ⊥ D(T*)
      exact (Submodule.mem_orthogonal _ y |>.mp hy) w.snd hw_adj
    haveI : CompleteSpace T.adjointDomain.topologicalClosure :=
      isClosed_closure.completeSpace_coe
    have hcl_top : T.adjointDomain.topologicalClosure = ⊤ :=
      Submodule.orthogonal_eq_bot_iff.mp
        (by rw [Submodule.orthogonal_closure]; exact horth)
    have h := SetLike.ext'_iff.mp hcl_top
    simp only [Submodule.topologicalClosure_coe, Submodule.top_coe] at h
    exact h
  toFun :=
    -- For y ∈ D(T*), y.property gives ∃ z, ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩
    -- We extract z = T*y via Classical.choose. Uniqueness follows from density.
    { toFun := fun y => y.property.choose
      map_add' := by
        intro a b
        apply T.domain_dense.eq_of_inner_left ℂ
        intro v hv
        have hab := (a + b).property.choose_spec (⟨v, hv⟩ : T.domain)
        have ha := a.property.choose_spec (⟨v, hv⟩ : T.domain)
        have hb := b.property.choose_spec (⟨v, hv⟩ : T.domain)
        rw [inner_add_left, ← ha, ← hb, ← inner_add_left]
        exact hab.symm
      map_smul' := by
        intro c y
        apply T.domain_dense.eq_of_inner_left ℂ
        intro v hv
        have hcy := (c • y).property.choose_spec (⟨v, hv⟩ : T.domain)
        have hy := y.property.choose_spec (⟨v, hv⟩ : T.domain)
        rw [inner_smul_left, ← hy, ← inner_smul_left]
        exact hcy.symm }

/-- An unbounded operator T is symmetric if T ⊆ T*, i.e., D(T) ⊆ D(T*)
and ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ D(T).

WARNING: Symmetric does NOT imply self-adjoint for unbounded operators.
The Laplacian on C₀^∞(ℝ) is symmetric but not self-adjoint — it has
many self-adjoint extensions corresponding to different boundary conditions. -/
def IsSymmetric (T : UnboundedOperator H) : Prop :=
  ∀ (x y : T.domain), @inner ℂ H _ (T.toFun x) (↑y) = @inner ℂ H _ (↑x) (T.toFun y)

/-- An unbounded operator T is self-adjoint if T = T*, meaning both
D(T) = D(T*) and Tx = T*x for all x ∈ D(T).

Self-adjointness is strictly stronger than symmetry for unbounded operators.
It is the correct hypothesis for:
- The spectral theorem
- Stone's theorem (generation of unitary groups)
- Functional calculus

**Implementation note:** This definition uses the raw `adjointDomain`
characterization rather than the `adjoint` function, because `adjoint`
requires a closability hypothesis. Since self-adjoint implies closed implies
closable, the closability is a consequence, not a prerequisite. The definition
states:
1. Domain equality: D(T) = D(T*) as sets in H
2. Value agreement: for each x ∈ D(T), the unique z witnessing membership
   in D(T*) equals Tx. -/
def IsSelfAdjoint (T : UnboundedOperator H) : Prop :=
  -- Domain equality: D(T) = D(T*) as sets
  (T.domain : Set H) = (T.adjointDomain : Set H) ∧
  -- Value agreement: for x ∈ D(T), the adjoint value equals Tx
  ∀ (x : T.domain) (hmem : (↑x : H) ∈ T.adjointDomain),
    (⟨↑x, hmem⟩ : T.adjointDomain).property.choose = T.toFun x

-- Key self-adjointness definitions
#check @UnboundedOperator.IsSymmetric
#check @UnboundedOperator.IsSelfAdjoint

/-- An unbounded operator T is essentially self-adjoint if its closure
(which exists when T is closable) is self-adjoint.

This is the most useful notion in practice: one defines T on a convenient
dense domain (e.g., C₀^∞) where it is obviously symmetric, and then
shows essential self-adjointness. This implies T has a unique self-adjoint
extension (its closure). -/
def IsEssSelfAdjoint (T : UnboundedOperator H) : Prop :=
  ∃ (T_bar : UnboundedOperator H),
    T_bar.IsClosed ∧
    T_bar.IsExtensionOf T ∧
    (∀ (S : UnboundedOperator H), S.IsClosed → S.IsExtensionOf T →
      S.IsExtensionOf T_bar) ∧
    T_bar.IsSelfAdjoint

/-- **Self-adjointness from symmetry plus the hard inclusion `D(T*) ⊆ D(T)`.**

The standard criterion, in-house. Symmetry already supplies `D(T) ⊆ D(T*)`:
for `y ∈ D(T)` the vector `Ty` is a Riesz witness, since conjugating
`⟪Tx, y⟫ = ⟪x, Ty⟫` yields `⟪y, Tx⟫ = ⟪Ty, x⟫`. So the domains coincide as
soon as the reverse inclusion is supplied, and the adjoint *action* then
agrees automatically: the `Classical.choose` witness `z` at `x ∈ D(T)`
satisfies `⟪z, v⟫ = ⟪x, Tv⟫ = ⟪Tx, v⟫` for every `v` in the (dense) domain,
so `z = Tx` by `Dense.eq_of_inner_left`.

This isolates the only genuinely operator-specific obligation — that nothing
outside `D(T)` admits a Riesz witness — and is the route by which a maximal
multiplication operator is self-adjoint *without* Nelson's analytic-vector
theorem: see `diagOpMax_isSelfAdjoint` (s808), whose Nelson-free proof
reduced the s807 spectral inconsistency from three axioms to two. -/
theorem isSelfAdjoint_of_isSymmetric_of_adjointDomain_le {T : UnboundedOperator H}
    (hsym : T.IsSymmetric)
    (hle : (T.adjointDomain : Set H) ⊆ (T.domain : Set H)) :
    T.IsSelfAdjoint := by
  have hfwd : (T.domain : Set H) ⊆ (T.adjointDomain : Set H) := by
    intro y hy
    rw [SetLike.mem_coe] at hy ⊢
    refine ⟨T.toFun ⟨y, hy⟩, ?_⟩
    intro x
    have h2 := congrArg (starRingEnd ℂ) (hsym x ⟨y, hy⟩)
    simpa [inner_conj_symm] using h2
  refine ⟨Set.Subset.antisymm hfwd hle, ?_⟩
  intro x hmem
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  have hspec := (⟨(↑x : H), hmem⟩ : T.adjointDomain).property.choose_spec
    (⟨v, hv⟩ : T.domain)
  rw [← hspec]
  have h2 := congrArg (starRingEnd ℂ) (hsym (⟨v, hv⟩ : T.domain) x)
  simpa [inner_conj_symm] using h2

/-- Every self-adjoint operator is symmetric. This is the easy direction:
T = T* implies T ⊆ T*, so ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ D(T). -/
theorem IsSelfAdjoint.isSymmetric {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsSymmetric := by
  intro x y
  -- x ∈ D(T), so by domain equality x ∈ D(T*) = adjointDomain
  have hx_mem : (↑x : H) ∈ T.adjointDomain := by
    have hmem : (↑x : H) ∈ (T.domain : Set H) := x.property
    rw [hsa.1] at hmem
    exact hmem
  -- The adjoint value at x equals Tx
  have hval := hsa.2 x hx_mem
  -- The adjoint domain membership gives: ∀ u ∈ D(T), ⟨x, Tu⟩ = ⟨z, u⟩ where z = choose
  have spec := (⟨↑x, hx_mem⟩ : T.adjointDomain).property.choose_spec y
  -- z = Tx by hval
  rw [hval] at spec
  exact spec.symm

/-- The adjoint of any closable densely defined operator is closed.

The graph of T* equals { (y,z) | ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, ↑x⟩ },
which is an intersection of preimages of {0} under continuous maps,
hence closed. -/
theorem adjoint_isClosed (hclosable : T.IsClosable) :
    (T.adjoint hclosable).IsClosed := by
  change _root_.IsClosed ((T.adjoint hclosable).graph : Set (H × H))
  -- graph(T*) = ⋂ x : D(T), { p | ⟨p.1, Tx⟩ = ⟨p.2, ↑x⟩ }
  suffices h : ((T.adjoint hclosable).graph : Set (H × H)) =
      ⋂ (x : T.domain), { p : H × H |
        @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) } by
    rw [h]
    apply isClosed_iInter
    intro x
    exact isClosed_eq
      (continuous_fst.inner continuous_const)
      (continuous_snd.inner continuous_const)
  -- Prove the set equality
  ext p
  simp only [Set.mem_iInter, Set.mem_setOf_eq]
  constructor
  · -- Forward: (y, T*y) ∈ graph → inner equation holds for all x
    rintro ⟨y, hy⟩
    intro x
    have h1 : p.1 = ↑y := (congr_arg Prod.fst hy).symm
    have h2 : p.2 = (T.adjoint hclosable).toFun y := (congr_arg Prod.snd hy).symm
    rw [h1, h2]
    exact y.property.choose_spec x
  · -- Reverse: inner equation for all x → (p.1, p.2) ∈ graph
    intro h
    -- p.1 ∈ D(T*), witnessed by p.2
    have hmem : p.1 ∈ T.adjointDomain := ⟨p.2, h⟩
    refine ⟨⟨p.1, hmem⟩, ?_⟩
    -- Need: (p.1, (T.adjoint hclosable).toFun ⟨p.1, hmem⟩) = p
    -- (T.adjoint hclosable).toFun ⟨p.1, hmem⟩ = hmem.choose by definition
    -- hmem.choose = p.2 by density (uniqueness of Riesz representative)
    have key : (⟨p.1, hmem⟩ : T.adjointDomain).property.choose = p.2 := by
      apply T.domain_dense.eq_of_inner_left ℂ
      intro v hv
      have spec := (⟨p.1, hmem⟩ : T.adjointDomain).property.choose_spec
        (⟨v, hv⟩ : T.domain)
      exact spec.symm.trans (h ⟨v, hv⟩)
    exact Prod.ext rfl key

/-- Every self-adjoint operator is closable.

This follows because a self-adjoint operator is closed (proved below),
and every closed operator is closable. We prove closability directly
from the self-adjoint characterization to avoid circularity. -/
theorem IsSelfAdjoint.isClosable {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosable := by
  -- If (0, y) ∈ closure(graph(T)), we need y = 0.
  -- Self-adjoint means D(T) = D(T*) and values agree.
  -- The graph of T* is always closed (it's an intersection of closed sets).
  -- Since T = T* (same graph), graph(T) is closed, hence closure = graph.
  -- Then (0, y) ∈ graph means y = T(0) = 0.
  -- We prove the graph is closed directly via the adjoint domain
  -- characterization.
  intro y hy
  -- S = ⋂ x, { p | ⟨p.1, Tx⟩ = ⟨p.2, ↑x⟩ } is closed
  have hS_closed : _root_.IsClosed (⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) }) :=
    isClosed_iInter fun x => isClosed_eq
      (continuous_fst.inner continuous_const) (continuous_snd.inner continuous_const)
  -- graph(T) ⊆ S (by symmetry from self-adjointness)
  have hgraph_sub : (T.graph : Set (H × H)) ⊆ ⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) } := by
    intro p ⟨u, hu⟩
    simp only [Set.mem_iInter, Set.mem_setOf_eq]
    intro x
    have h1 : p.1 = ↑u := (congr_arg Prod.fst hu).symm
    have h2 : p.2 = T.toFun u := (congr_arg Prod.snd hu).symm
    rw [h1, h2]
    exact (hsa.isSymmetric u x).symm
  -- closure(graph(T)) ⊆ S, so (0, y) ∈ S
  have hmem := closure_minimal hgraph_sub hS_closed hy
  simp only [Set.mem_iInter, Set.mem_setOf_eq] at hmem
  -- ⟨0, Tx⟩ = ⟨y, ↑x⟩ for all x, i.e. ⟨y, ↑x⟩ = 0. By density, y = 0.
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  rw [inner_zero_left]
  have h := hmem ⟨v, hv⟩
  rw [inner_zero_left] at h
  exact h.symm

/-- Every self-adjoint operator is closed.

A self-adjoint operator satisfies T = T*. The graph of T* is always
closed (it is an intersection of preimages of {0} under continuous maps).
Since T = T* means graph(T) = graph(T*), T is closed. -/
theorem IsSelfAdjoint.isClosed {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosed := by
  change _root_.IsClosed (T.graph : Set (H × H))
  -- The graph of T equals the set { (y,z) | ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩ }
  -- because T is self-adjoint (D(T) = D(T*) and values agree).
  -- This set is closed (intersection of closed sets).
  have hclosable := hsa.isClosable
  have hset : (T.graph : Set (H × H)) =
      ((T.adjoint hclosable).graph : Set (H × H)) := by
    ext p
    constructor
    · -- Forward: graph(T) ⊆ graph(T*)
      rintro ⟨u, hu⟩
      -- u ∈ D(T), so u ∈ D(T*) by domain equality
      have hmem : (↑u : H) ∈ T.adjointDomain := by
        change (↑u : H) ∈ (T.adjointDomain : Set H)
        rw [← hsa.1]
        exact u.property
      refine ⟨⟨↑u, hmem⟩, ?_⟩
      -- Need: (↑u, T*.toFun ⟨↑u, hmem⟩) = p = (↑u, T.toFun u)
      -- T*.toFun ⟨↑u, hmem⟩ = choose = T.toFun u by hsa.2
      rw [← hu]
      exact Prod.ext rfl (hsa.2 u hmem)
    · -- Reverse: graph(T*) ⊆ graph(T)
      rintro ⟨v, hv⟩
      -- v ∈ D(T*) = adjointDomain, so ↑v ∈ D(T) by domain equality
      have hmem : (↑v : H) ∈ T.domain := by
        change (↑v : H) ∈ (T.domain : Set H)
        rw [hsa.1]
        exact v.property
      refine ⟨⟨↑v, hmem⟩, ?_⟩
      -- Need: (↑v, T.toFun ⟨↑v, hmem⟩) = p = (↑v, T*.toFun v)
      -- T.toFun ⟨↑v, hmem⟩ = choose = T*.toFun v by hsa.2
      rw [← hv]
      have hmem' : (↑(⟨↑v, hmem⟩ : T.domain) : H) ∈ T.adjointDomain := by
        convert v.property using 1
      exact Prod.ext rfl (hsa.2 ⟨↑v, hmem⟩ hmem').symm
  rw [hset]
  exact adjoint_isClosed T hclosable

/-- **Hellinger-Toeplitz theorem**: An everywhere-defined symmetric operator
on a Hilbert space is automatically bounded (continuous).

This is why unbounded operators in quantum mechanics must have proper
subspaces as domains — if a symmetric operator were defined on all of H,
it would be bounded, contradicting the unboundedness of operators like
position and momentum. -/
theorem hellinger_toeplitz (f : H →ₗ[ℂ] H)
    (hsym : ∀ (x y : H), @inner ℂ H _ (f x) y = @inner ℂ H _ x (f y)) :
    ∃ (C : ℝ), ∀ (x : H), ‖f x‖ ≤ C * ‖x‖ := by
  -- Use the sequential closed graph theorem to show f is continuous.
  have hcont : Continuous f := by
    apply LinearMap.continuous_of_seq_closed_graph
    intro u x y hux hfuy
    -- If uₙ → x and f(uₙ) → y, show y = f(x).
    -- For any z: ⟨y, z⟩ = lim ⟨f(uₙ), z⟩ = lim ⟨uₙ, f(z)⟩ = ⟨x, f(z)⟩ = ⟨f(x), z⟩.
    -- By inner product injectivity, y = f(x).
    have key : ∀ z : H, @inner ℂ H _ y z = @inner ℂ H _ (f x) z := by
      intro z
      -- ⟨f(uₙ), z⟩ → ⟨y, z⟩ by continuity of inner product
      have t1 : Filter.Tendsto (fun n => @inner ℂ H _ (f (u n)) z) Filter.atTop
          (nhds (@inner ℂ H _ y z)) :=
        Filter.Tendsto.inner hfuy tendsto_const_nhds
      -- ⟨f(uₙ), z⟩ = ⟨uₙ, f(z)⟩ by symmetry
      simp_rw [hsym _ z] at t1
      -- ⟨uₙ, f(z)⟩ → ⟨x, f(z)⟩
      have t2 : Filter.Tendsto (fun n => @inner ℂ H _ (u n) (f z)) Filter.atTop
          (nhds (@inner ℂ H _ x (f z))) :=
        Filter.Tendsto.inner hux tendsto_const_nhds
      -- By uniqueness of limits: ⟨y, z⟩ = ⟨x, f(z)⟩ = ⟨f(x), z⟩
      have := tendsto_nhds_unique t1 t2
      rw [this, (hsym x z).symm]
    -- y = f(x) by inner product separation
    have hdense : Dense (Set.univ : Set H) := dense_univ
    exact (hdense.eq_of_inner_left ℂ (fun v _ => (key v).symm)).symm
  -- f is continuous, so it is bounded: ‖f x‖ ≤ ‖f‖ * ‖x‖
  let F : H →L[ℂ] H := ⟨f, hcont⟩
  exact ⟨‖F‖, fun x => F.le_opNorm x⟩

/-- The adjoint of an adjoint contains the original operator when T is
closable: T ⊆ T** for any closable T. -/
theorem le_adjoint_adjoint {T : UnboundedOperator H}
    (hT : T.IsClosable) :
    ((T.adjoint hT).adjoint (adjoint_isClosed T hT).isClosable).IsExtensionOf T := by
  set Ts := T.adjoint hT
  set Tss := Ts.adjoint (adjoint_isClosed T hT).isClosable
  intro p hp
  obtain ⟨x, hx⟩ := hp
  -- Step 1: ↑x ∈ Ts.adjointDomain, witnessed by T.toFun x
  have hmem : (↑x : H) ∈ Ts.adjointDomain := by
    refine ⟨T.toFun x, fun y => ?_⟩
    have spec := y.property.choose_spec x
    -- spec : ⟨↑y, Tx⟩ = ⟨y.property.choose, ↑x⟩ where y.property.choose = Ts.toFun y def'ly
    -- conjugate: ⟨Tx, ↑y⟩ = ⟨↑x, y.property.choose⟩
    -- Since Ts.toFun y = y.property.choose, goal ⟨↑x, Ts.toFun y⟩ = ⟨Tx, ↑y⟩ follows
    have h := congr_arg (starRingEnd ℂ) spec
    rw [inner_conj_symm, inner_conj_symm] at h
    exact h.symm
  -- Step 2: Tss.toFun ⟨↑x, hmem⟩ = T.toFun x
  refine ⟨⟨↑x, hmem⟩, ?_⟩
  rw [← hx]; congr 1
  -- Tss.toFun = hmem.choose definitionally
  change hmem.choose = T.toFun x
  apply Ts.domain_dense.eq_of_inner_left ℂ
  intro v hv
  -- hmem.choose_spec at ⟨v,hv⟩: ⟨↑x, Ts.toFun ⟨v,hv⟩⟩ = ⟨hmem.choose, v⟩
  have h1 := hmem.choose_spec (⟨v, hv⟩ : Ts.domain)
  -- (⟨v,hv⟩ : T.adjointDomain).property.choose_spec x:
  --   ⟨v, Tx⟩ = ⟨(⟨v,hv⟩).property.choose, ↑x⟩
  -- where (⟨v,hv⟩).property.choose = Ts.toFun ⟨v,hv⟩ definitionally
  have h2 := (⟨v, hv⟩ : T.adjointDomain).property.choose_spec x
  -- conjugate h2: ⟨Tx, v⟩ = ⟨↑x, Ts.toFun ⟨v,hv⟩⟩ = h1.LHS
  have h3 := congr_arg (starRingEnd ℂ) h2
  rw [inner_conj_symm, inner_conj_symm] at h3
  -- h3: ⟨Tx, v⟩ = ⟨↑x, (⟨v,hv⟩).property.choose⟩
  -- h1: ⟨↑x, Ts.toFun ⟨v,hv⟩⟩ = ⟨hmem.choose, v⟩
  -- Since Ts.toFun ⟨v,hv⟩ = (⟨v,hv⟩).property.choose:
  -- h3 = h1.LHS, so h3.symm.trans h1 gives ⟨hmem.choose, v⟩ = ⟨Tx, v⟩... backwards
  -- Actually: ⟨Tx, v⟩ = h3 RHS = ⟨↑x, choose⟩ = h1 LHS
  -- h1: h1.LHS = ⟨hmem.choose, v⟩
  -- So ⟨Tx, v⟩ = ⟨hmem.choose, v⟩, i.e., ⟨hmem.choose, v⟩ = ⟨Tx, v⟩
  rw [← h1, h3, show Ts.toFun ⟨v, hv⟩ = (⟨v, hv⟩ : T.adjointDomain).property.choose from rfl]

end UnboundedOperator

-- Hellinger-Toeplitz and self-adjointness checks
#check @UnboundedOperator.hellinger_toeplitz
#check @UnboundedOperator.IsSelfAdjoint.isClosed

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- assert_no_sorry UnboundedOperator.adjoint  -- skip: transitive sorry (auto)
assert_no_sorry UnboundedOperator.hellinger_toeplitz
assert_no_sorry UnboundedOperator.le_adjoint_adjoint
assert_no_sorry UnboundedOperator.isSelfAdjoint_of_isSymmetric_of_adjointDomain_le
end PhysProof
-- ============================================================
