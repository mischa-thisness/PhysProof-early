/- @dashboard
id: unbounded_basic
label: Unbounded Operators
phase: 1
difficulty: hard
blocks: adjoint, semigroup
blockedBy:
desc: Linear operators not defined on the full Hilbert space; foundation of quantum mechanics
relevance: Every physically meaningful quantum observable (position, momentum, Hamiltonian) is an unbounded operator. The Yang-Mills Hamiltonian H is unbounded and its spectral properties (mass gap = inf of positive spectrum) cannot even be stated without a rigorous unbounded operator theory.
diffRationale: Mathlib has LinearPMap (partial linear maps) and basic adjoint theory, but no dedicated unbounded operator library with closed operators, cores, or graph norms. Domain management creates pervasive dependent-type challenges with no existing solution to build on. All 0 sorrys resolved.
ref: Reed & Simon Vol. I, Ch. VIII
url: https://en.wikipedia.org/wiki/Unbounded_operator
links:
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
  - Closed operator (Wikipedia) | https://en.wikipedia.org/wiki/Closed_operator | wiki
  - Hellinger-Toeplitz theorem (Wikipedia) | https://en.wikipedia.org/wiki/Hellinger%E2%80%93Toeplitz_theorem | wiki
  - Mathlib: InnerProductSpace.LinearPMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html | mathlib
  - Mathlib: LinearPMap (partial linear maps) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/LinearPMap.html | mathlib
  - Mathlib: InnerProductSpace.Basic | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - nLab: unbounded operator | https://ncatlab.org/nlab/show/unbounded+operator | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Ibort-Marmo-Perez-Pardo 2014: Self-adjoint extensions and symmetries in quantum mechanics | https://arxiv.org/abs/1402.5537 | paper
  - Goldbring 2024: Short nonstandard proof of the Spectral Theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2407.16136 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Unbounded Linear Operators on Hilbert Spaces

This file defines unbounded linear operators on Hilbert spaces and their
basic properties. Unlike bounded (continuous) operators which are defined
on the entire space, unbounded operators are defined only on a dense
subspace (their domain).

## Main definitions

* `PhysProof.UnboundedOperator` — an unbounded linear operator consisting
  of a dense domain submodule and a linear map from that domain into the
  ambient Hilbert space.
* `PhysProof.UnboundedOperator.graph` — the graph of an unbounded operator
  as a submodule of H x H.
* `PhysProof.UnboundedOperator.IsClosed` — an operator is closed if its
  graph is closed in H x H.
* `PhysProof.UnboundedOperator.IsClosable` — an operator is closable if
  the closure of its graph is itself a graph of an operator.
* `PhysProof.UnboundedOperator.IsCore` — a subspace is a core for an
  operator if restricting and then closing recovers the full operator.
* `PhysProof.UnboundedOperator.IsExtensionOf` — T extends S when S's graph
  is contained in T's graph.
* `PhysProof.UnboundedOperator.restrict` — restriction of T to a dense
  submodule of its domain.
* `PhysProof.UnboundedOperator.ofContinuousLinearMap` — embeds a bounded
  operator as an unbounded operator with domain = top.

## Connection to Yang-Mills

Unbounded operators are the starting point for the entire Yang-Mills mass gap
formalization. The Yang-Mills Hamiltonian H is an unbounded self-adjoint
operator, and the mass gap is defined as the infimum of its positive spectrum.
Without a rigorous unbounded operator library -- including closed operators,
cores, and graph topology -- none of the spectral theory (Phases 1C-1E) can
even be stated.
-/

/- PLAIN
Imagine two recipes that both make the same sauce, except one only works for a handful of ingredients while the other works for those *plus* many more — and crucially, the bigger recipe gives the **identical** result on the smaller recipe's ingredients. This file defines exactly that "the bigger one **extends** the smaller one" relationship for the mathematical machines (operators) that physics uses to read off quantities like energy — machines that simply refuse to run on certain inputs. Formally, each machine is drawn as its graph, and extension just means the smaller machine's graph sits inside the bigger one's: same line, shorter reach.
confidence: 84
breaks: The metaphor omits that each domain must be dense and the map linear, and that the 'line' is really a submodule of H×H, not a literal curve.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="14" x2="14" y2="60" stroke="var(--text2)"/>
  <line x1="14" y1="60" x2="70" y2="60" stroke="var(--text2)"/>
  <line x1="14" y1="60" x2="66" y2="18" stroke="var(--text2)"/>
  <line x1="14" y1="60" x2="40" y2="39" stroke="var(--green)" stroke-width="2.6"/>
  <circle cx="14" cy="60" r="2.4" stroke="var(--text2)"/>
  <circle cx="40" cy="39" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="66" cy="18" r="2.4" stroke="var(--text2)"/>
  <line x1="40" y1="39" x2="40" y2="60" stroke="var(--text2)" stroke-width="1"/>
  <line x1="14" y1="66" x2="40" y2="66" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="66" x2="66" y2="66" stroke="var(--text2)"/>
</svg>
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. VIII: unbounded operators on Hilbert spaces; dense domains; closed operators; graph topology; cores"

TEXTBOOK: Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  doi: 10.1007/978-94-007-4753-1_8
  "Ch. 1: basic definitions and properties of unbounded operators; closability; extensions"

TEXTBOOK: Kato, Perturbation Theory for Linear Operators (2nd ed.), Springer 1976
  url: https://doi.org/10.1007/978-3-642-66282-9
  doi: 10.1007/978-3-662-12678-3_9
  cited_by: 11
  "Ch. III-IV: closedness, closability, graph norm; perturbation of closed operators"

PAPER: von Neumann, Allgemeine Eigenwerttheorie Hermitescher Funktionaloperatoren, Math. Ann. 102 (1930) 49-131
  url: https://doi.org/10.1007/BF01782338
  doi: 10.1007/bf01782338
  cited_by: 368
  "Foundation of unbounded operator theory in Hilbert spaces; closed graph theorem applications"

TEXTBOOK: Weidmann, Linear Operators in Hilbert Spaces, Springer 1980
  url: https://doi.org/10.1007/978-1-4612-6027-1
  doi: 10.1007/978-1-4612-6027-1
  cited_by: 679
  "Ch. 4-5: unbounded operators, closed operators, and the graph topology"

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149
-/

/- NARRATIVE
This file formalizes unbounded linear operators on Hilbert spaces, the mathematical
objects that represent every physical observable in quantum mechanics -- position,
momentum, energy -- none of which can be modeled as bounded operators on the full space.
Following the standard treatment in Reed and Simon (Vol. I, Ch. VIII) and Schmudgen (Ch.
1), the formalization defines an unbounded operator as a dense domain submodule paired
with a linear map into the ambient Hilbert space, then builds the core apparatus: the
operator graph as a submodule of H x H, closedness (graph is topologically closed),
closability (the closure of the graph remains single-valued), cores (dense subdomains
whose closure recovers the full operator), extensions, and restriction. The key theorem
proves operator extensionality -- two operators with equal graphs are equal -- via a
three-stage argument that lifts set-level domain equality through Submodule equality and
then matches values pointwise using graph membership, and a second theorem establishes
that every closed operator is closable by exploiting linearity to show T(0) = 0. In
experimental physics, this infrastructure is invisible but load-bearing: every
self-adjoint Hamiltonian generating time evolution, every spectral decomposition
measuring energy levels, and every scattering amplitude computed from resolvent operators
presupposes a rigorous domain theory for unbounded operators. The file is fully proved
with zero open sorries, and an assert_no_sorry regression guard locks this status; it
serves as the foundation layer that the adjoint, spectral, and semigroup theories all
depend on for the eventual formalization of the Yang-Mills Hamiltonian and its mass gap.
-/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- An unbounded linear operator on a Hilbert space.

An unbounded operator T on a Hilbert space H consists of:
- A dense subspace D(T) ⊆ H (the domain)
- A linear map T : D(T) → H

Unlike bounded (continuous) operators, T is not defined on all of H
and is not required to be continuous. Examples from physics:
- Position operator: (x̂ψ)(x) = xψ(x), domain = {ψ ∈ L² | xψ ∈ L²}
- Momentum operator: (p̂ψ)(x) = -iℏψ'(x), domain = {ψ ∈ L² | ψ' ∈ L²}
- Hamiltonians: H = -Δ + V, domain depends on V

-- gemini-suggest: domain mismatches are a frequent source of errors in formalizing unbounded operators; consider using a unified "domain-safe" composition or addition helper to manage the intersecting submodules.
-- STATUS: DEFERRED — good idea but premature abstraction. Domain tracking is done correctly case-by-case already. -/
structure UnboundedOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The domain of the operator, a ℂ-submodule of H -/
  domain : Submodule ℂ H
  /-- The domain is dense in H -/
  domain_dense : Dense (domain : Set H)
  /-- The operator as a ℂ-linear map from the domain to H -/
  toFun : domain →ₗ[ℂ] H

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- Coerce an unbounded operator to a function from its domain to H. -/
instance : CoeFun (UnboundedOperator H) (fun T => T.domain → H) :=
  ⟨fun T => T.toFun⟩

/-- The graph of an unbounded operator T, as a submodule of H × H.
The graph is {(x, Tx) | x ∈ D(T)}. -/
def graph : Submodule ℂ (H × H) where
  carrier := { p | ∃ (x : T.domain), (↑x, T.toFun x) = p }
  add_mem' := by
    intro a b ha hb
    obtain ⟨xa, hxa⟩ := ha
    obtain ⟨xb, hxb⟩ := hb
    exact ⟨xa + xb, by
      simp only [map_add, Submodule.coe_add]
      rw [← hxa, ← hxb]
      simp [Prod.mk_add_mk]⟩
  zero_mem' := ⟨0, by simp⟩
  smul_mem' := by
    intro c p hp
    obtain ⟨x, hx⟩ := hp
    exact ⟨c • x, by
      simp only [map_smul, Submodule.coe_smul]
      rw [← hx]
      simp [Prod.smul_mk]⟩

/-- An unbounded operator is closed if its graph is a closed subset of H × H. -/
def IsClosed (T : UnboundedOperator H) : Prop :=
  _root_.IsClosed (T.graph : Set (H × H))

/-- An unbounded operator is closable if whenever (0, y) lies in the
closure of its graph, then y = 0. This is the standard criterion:
it ensures the closure of the graph is still a graph (i.e., single-valued). -/
def IsClosable (T : UnboundedOperator H) : Prop :=
  ∀ (y : H), ((0 : H), y) ∈ closure (T.graph : Set (H × H)) → y = 0

/-- A subspace S of the domain is a core for T if T is the closure of
its restriction to S. Equivalently, S is a core if the closure of
{(x, Tx) | x ∈ S} equals the graph of T.

Cores are important in physics because one often defines an operator on
a convenient dense subspace (e.g., smooth compactly supported functions)
and then takes the closure. -/
def IsCore (T : UnboundedOperator H) (S : Submodule ℂ H) (hST : S ≤ T.domain) : Prop :=
  closure ({ p : H × H | ∃ (x : S), ((x : H), T.toFun ⟨x, hST x.property⟩) = p })
    = (T.graph : Set (H × H))
  -- SORRY STATUS: N/A (this is a Prop definition, no proof needed)

/-- An unbounded operator T extends another operator S.
This means the graph of S is contained in the graph of T,
i.e., D(S) ⊆ D(T) and Tx = Sx for all x ∈ D(S). -/
def IsExtensionOf (T S : UnboundedOperator H) : Prop :=
  (S.graph : Set (H × H)) ⊆ (T.graph : Set (H × H))

/-- Two unbounded operators are equal if they have the same graph. -/
theorem ext {S T : UnboundedOperator H}
    (h : (S.graph : Set (H × H)) = (T.graph : Set (H × H))) : S = T := by
  -- Step 1: Show the domains are equal as sets
  have hdom_set : (S.domain : Set H) = (T.domain : Set H) := by
    ext x
    constructor
    · intro hx
      have hmem : (x, S.toFun ⟨x, hx⟩) ∈ (T.graph : Set (H × H)) := by
        rw [← h]; exact ⟨⟨x, hx⟩, rfl⟩
      obtain ⟨⟨y, hy⟩, heq⟩ := hmem
      have : y = x := congr_arg Prod.fst heq
      rw [← this]; exact hy
    · intro hx
      have hmem : (x, T.toFun ⟨x, hx⟩) ∈ (S.graph : Set (H × H)) := by
        rw [h]; exact ⟨⟨x, hx⟩, rfl⟩
      obtain ⟨⟨y, hy⟩, heq⟩ := hmem
      have : y = x := congr_arg Prod.fst heq
      rw [← this]; exact hy
  -- Step 2: Lift to Submodule equality
  have hdom : S.domain = T.domain := SetLike.ext' hdom_set
  -- Step 3: Destructure and use domain equality
  obtain ⟨Sd, Sd_dense, Sf⟩ := S
  obtain ⟨Td, Td_dense, Tf⟩ := T
  simp only at hdom
  subst hdom
  -- Now Sd = Td, so Sf and Tf are both linear maps from the same domain
  simp only [mk.injEq, heq_eq_eq, true_and]
  ext ⟨x, hx⟩
  -- (x, Sf ⟨x, hx⟩) is in graph S = graph T, so it matches some (y, Tf y)
  have hmem : (x, Sf ⟨x, hx⟩) ∈ (graph { domain := Sd, domain_dense := Td_dense, toFun := Tf } : Set (H × H)) := by
    rw [← h]; exact ⟨⟨x, hx⟩, rfl⟩
  obtain ⟨⟨y, hy⟩, heq⟩ := hmem
  have hfst : y = x := congr_arg Prod.fst heq
  have hsnd : Tf ⟨y, hy⟩ = Sf ⟨x, hx⟩ := congr_arg Prod.snd heq
  subst hfst
  exact hsnd.symm

/-- The restriction of T to a submodule S of its domain. -/
def restrict (T : UnboundedOperator H) (S : Submodule ℂ H) (hST : S ≤ T.domain)
    (hS_dense : Dense (S : Set H)) : UnboundedOperator H where
  domain := S
  domain_dense := hS_dense
  toFun := T.toFun.comp (Submodule.inclusion hST)

/-- Every closed operator is closable. -/
theorem IsClosed.isClosable (hT : T.IsClosed) : T.IsClosable := by
  intro y hy
  -- If the graph is closed, closure of graph = graph
  rw [hT.closure_eq] at hy
  -- So (0, y) ∈ graph means ∃ x ∈ domain, (↑x, T x) = (0, y)
  obtain ⟨x, hx⟩ := hy
  -- From the pair equality: ↑x = 0 and T x = y
  have hx1 : (↑x : H) = 0 := congr_arg Prod.fst hx
  have hx2 : T.toFun x = y := congr_arg Prod.snd hx
  -- Since T is linear, T(0) = 0, and ↑x = 0 means x = 0 in the submodule
  rw [← hx2]
  have : x = 0 := by
    ext
    exact hx1
  rw [this, map_zero]

/-- A bounded linear map can be viewed as an unbounded operator with domain = ⊤. -/
def ofContinuousLinearMap (f : H →L[ℂ] H) : UnboundedOperator H where
  domain := ⊤
  domain_dense := by
    rw [Submodule.top_coe]
    exact dense_univ
  toFun := f.toLinearMap.comp (Submodule.subtype ⊤)

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry UnboundedOperator.ext
end PhysProof
-- ============================================================
