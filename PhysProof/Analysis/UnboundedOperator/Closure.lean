/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The closure of a closable unbounded operator (s591)

`Basic.lean` defines the *predicates* `IsClosed`, `IsClosable`, `IsCore` and
`IsExtensionOf`, but never constructs the closure `T̄` of a closable operator as
an `UnboundedOperator` — so the honest full-spectrum statement
`σ(T̄) = closure σₚ(T)` (the s588 deferral) had no `T̄` to talk about. This module
builds it.

The construction reuses Mathlib's graph machinery rather than re-deriving the
single-valued-graph-to-linear-map step by hand:

* the closed graph is the topological closure `T.graph.topologicalClosure`
  (a submodule of `H × H`, closed by `Submodule.isClosed_topologicalClosure`);
* `T.IsClosable` is *exactly* the single-valuedness hypothesis that
  `Submodule.toLinearPMap` needs — `(0, y)` in the closed graph forces `y = 0`;
* `Submodule.toLinearPMap` then produces a `LinearPMap` whose graph is the closed
  graph (`toLinearPMap_graph_eq`), which `ofLinearPMap` bridges to an
  `UnboundedOperator` once we check the projected domain is dense (it contains the
  dense `T.domain`).

The payoff theorems: `closure_graph` (the closure's graph IS the topological
closure of `T`'s graph), `closure_isClosed` (`T̄` is a closed operator), and
`closure_isExtension` (`T̄` extends `T`). No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.1 (closed and
  closable operators, the closure `T̄`).
-/

/- @dashboard
id: operator_closure
label: Closure of a closable operator (Closure)
phase: 1
difficulty: medium
blocks:
blockedBy: adjoint, unbounded_basic
desc: Constructs the closure T-bar of a closable in-house UnboundedOperator — domain and action read off the topological closure of the graph via Mathlib's Submodule.toLinearPMap — together with the ofLinearPMap bridge turning any dense-domain LinearPMap into an UnboundedOperator, and the transport of Mathlib LinearPMap self-adjointness into the in-house predicate.
relevance: Supplies the T-bar that the honest full-spectrum statements (the s588 deferral) needed to even be stated, and proves the closure toolkit: closure_graph (defining property), closure_isClosed, closure_isExtension, minimality, idempotence, and the standard equivalence isEssSelfAdjoint_iff_closure_isSelfAdjoint. The generic bridge ofLinearPMap_isSelfAdjoint is the load-bearing export: it carries Mathlib self-adjointness across the Riesz-witness vs continuity convention gap, and is what lets the maximal multiplication operator enter the in-house spectral decomposition (unbdMulUO_isSelfAdjoint).
ref: PhysProof/Analysis/UnboundedOperator/Basic.lean, PhysProof/Analysis/UnboundedOperator/Adjoint.lean, PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Closed operator (Wikipedia) | https://en.wikipedia.org/wiki/Closed_operator | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Mathlib: LinearPMap (partial linear maps) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/LinearPMap.html | mathlib
---
# The closure of a closable operator

Builds the minimal closed extension T-bar of a closable unbounded operator on
Mathlib's graph machinery: closability is exactly the single-valuedness that
`Submodule.toLinearPMap` needs on the closed graph. Payoffs: the closure is
closed, extends T, is minimal and idempotent, and essential self-adjointness is
equivalent to self-adjointness of the closure. Sorry-free, no axioms; all 20
declarations carry `assert_no_sorry` guards.
-/
/- PLAIN
A partially drawn curve can be completed by adding every point its existing dots already crowd toward: this file builds that **completion** for partially defined operators and proves the completed version is the smallest closed extension, that completing twice adds nothing, and that the original behaves ideally symmetrically exactly when its completion does. The one prerequisite is that the dots never crowd toward two different values at once - otherwise the tracing is ambiguous and the construction falls back to a dummy.
confidence: 76
breaks: adding crowded-toward points suggests interpolation, but closure adds only genuine limit points of the graph, which lives in a product of Hilbert spaces rather than a plane
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="14" cy="52" r="1.8" fill="var(--text2)" stroke="none"/>
  <circle cx="22" cy="46" r="1.8" fill="var(--text2)" stroke="none"/>
  <circle cx="30" cy="41" r="1.8" fill="var(--text2)" stroke="none"/>
  <circle cx="38" cy="37" r="1.8" fill="var(--text2)" stroke="none"/>
  <circle cx="46" cy="34" r="1.8" fill="var(--text2)" stroke="none"/>
  <circle cx="54" cy="32" r="1.8" fill="var(--text2)" stroke="none"/>
  <circle cx="62" cy="31" r="2.4" stroke="var(--green)"/>
  <path d="M14 52 C 34 40, 50 33, 62 31" stroke="var(--green)" opacity="0.85"/>
  <text x="10" y="68" font-size="7" fill="var(--green)" stroke="none">add every limit the dots approach</text>
  <text x="10" y="20" font-size="7" fill="var(--text3)" stroke="none">graph, then its closure</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.Basic
import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.LinearAlgebra.LinearPMap
import Mathlib.Analysis.InnerProductSpace.LinearPMap
import Mathlib.Topology.Algebra.Module.Basic

namespace PhysProof

namespace UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### Bridge: a dense-domain `LinearPMap` is an `UnboundedOperator` -/

/-- **Bridge.** A Mathlib `LinearPMap` on `H` with *dense* domain is exactly the
data of an `UnboundedOperator H`. -/
def ofLinearPMap (f : H →ₗ.[ℂ] H) (hd : Dense (f.domain : Set H)) : UnboundedOperator H where
  domain := f.domain
  domain_dense := hd
  toFun := f.toFun

@[simp] lemma ofLinearPMap_domain (f : H →ₗ.[ℂ] H) (hd : Dense (f.domain : Set H)) :
    (ofLinearPMap f hd).domain = f.domain := rfl

@[simp] lemma ofLinearPMap_toFun (f : H →ₗ.[ℂ] H) (hd : Dense (f.domain : Set H)) :
    (ofLinearPMap f hd).toFun = f.toFun := rfl

/-- The project graph of `ofLinearPMap f` coincides with Mathlib's
`LinearPMap.graph f`. -/
lemma ofLinearPMap_graph (f : H →ₗ.[ℂ] H) (hd : Dense (f.domain : Set H)) :
    ((ofLinearPMap f hd).graph : Set (H × H)) = (f.graph : Set (H × H)) := by
  ext p
  simp only [SetLike.mem_coe, LinearPMap.mem_graph_iff]
  constructor
  · rintro ⟨x, hx⟩
    exact ⟨x, congrArg Prod.fst hx, congrArg Prod.snd hx⟩
  · rintro ⟨y, hy1, hy2⟩
    exact ⟨y, Prod.ext hy1 hy2⟩

/-! ### Bridge: in-house self-adjointness from Mathlib `LinearPMap` self-adjointness -/

/-- **The in-house adjoint domain of `ofLinearPMap f` is Mathlib's `f†.domain`.** The two
characterisations agree as *sets* in `H`: the in-house `adjointDomain` (Riesz-witness form
`∃ z, ∀ x, ⟪y, f x⟫ = ⟪z, x⟫`) and Mathlib's `f.adjoint.domain` (continuity of `x ↦ ⟪y, f x⟫`).

The conventions match without a conjugation flip: the in-house witness `z` (with `⟪y, f x⟫ = ⟪z, x⟫`)
is precisely the `w` of `LinearPMap.mem_adjoint_domain_of_exists`, and the formal-adjoint identity
`⟪f† y, x⟫ = ⟪y, f x⟫` (`adjoint_isFormalAdjoint`) supplies the witness in the reverse direction. -/
lemma ofLinearPMap_adjointDomain_eq (f : H →ₗ.[ℂ] H) (hd : Dense (f.domain : Set H)) :
    ((ofLinearPMap f hd).adjointDomain : Set H) = (f.adjoint.domain : Set H) := by
  ext y
  simp only [SetLike.mem_coe]
  constructor
  · rintro ⟨z, hz⟩
    exact LinearPMap.mem_adjoint_domain_of_exists y ⟨z, fun x => (hz x).symm⟩
  · intro hy
    exact ⟨f.adjoint ⟨y, hy⟩, fun x => (LinearPMap.adjoint_isFormalAdjoint hd ⟨y, hy⟩ x).symm⟩

/-- **The in-house adjoint value of `ofLinearPMap f` agrees with Mathlib's `f† y`.** For
`y ∈ D(f†)`, the `Classical.choose` witness of in-house adjoint-domain membership (the in-house
adjoint action) equals `f.adjoint y`. Pinned by density (`domain_dense.eq_of_inner_left`) against
the formal-adjoint identity. -/
lemma ofLinearPMap_adjoint_choose_eq (f : H →ₗ.[ℂ] H) (hd : Dense (f.domain : Set H)) (y : H)
    (hy : y ∈ (ofLinearPMap f hd).adjointDomain) (hy' : y ∈ f.adjoint.domain) :
    (⟨y, hy⟩ : (ofLinearPMap f hd).adjointDomain).property.choose = f.adjoint ⟨y, hy'⟩ := by
  apply hd.eq_of_inner_left ℂ
  intro v hv
  have hspec := (⟨y, hy⟩ : (ofLinearPMap f hd).adjointDomain).property.choose_spec
    (⟨v, hv⟩ : (ofLinearPMap f hd).domain)
  have hfa := LinearPMap.adjoint_isFormalAdjoint hd ⟨y, hy'⟩ ⟨v, hv⟩
  rw [← hspec, hfa]
  rfl

/-- **Generic bridge: in-house self-adjointness from Mathlib `LinearPMap` self-adjointness.** If a
densely-defined Mathlib `LinearPMap` `f` is self-adjoint in the star-algebra sense (`f† = f`), then
the `UnboundedOperator` `ofLinearPMap f hd` is self-adjoint in the in-house
`PhysProof.UnboundedOperator.IsSelfAdjoint` sense (domain set-equality + adjoint-action agreement).

This is **not** a `rfl`: it re-derives the in-house Riesz-witness characterisation across the gap to
Mathlib's continuity-based `adjointDomain`, via `ofLinearPMap_adjointDomain_eq` for the domains and
the formal-adjoint identity for the action. The specialisation to the maximal multiplication operator
(`unbdMulUO_isSelfAdjoint`) is the intended consumer; the lemma is stated generically for reuse by
any in-house `UnboundedOperator` built through `ofLinearPMap`. -/
theorem ofLinearPMap_isSelfAdjoint {f : H →ₗ.[ℂ] H} (hd : Dense (f.domain : Set H))
    (hsa : _root_.IsSelfAdjoint f) : (ofLinearPMap f hd).IsSelfAdjoint := by
  rw [LinearPMap.isSelfAdjoint_def] at hsa
  have hdomeq : f.adjoint.domain = f.domain := congrArg LinearPMap.domain hsa
  refine ⟨?_, ?_⟩
  · -- Domain set-equality: D(ofLinearPMap f) = D(f†) = D(f) = D(ofLinearPMap f).
    rw [ofLinearPMap_adjointDomain_eq f hd, hdomeq]
    rfl
  · -- Adjoint-action agreement: the in-house choose equals `f.toFun x`.
    intro x hmem
    apply hd.eq_of_inner_left ℂ
    intro v hv
    have hspec := (⟨↑x, hmem⟩ : (ofLinearPMap f hd).adjointDomain).property.choose_spec
      (⟨v, hv⟩ : (ofLinearPMap f hd).domain)
    have hxfd : (↑x : H) ∈ f.adjoint.domain := by rw [hdomeq]; exact x.property
    have hfa := LinearPMap.adjoint_isFormalAdjoint hd ⟨↑x, hxfd⟩ ⟨v, hv⟩
    have hval : f.adjoint ⟨↑x, hxfd⟩ = f.toFun x := by
      rw [(LinearPMap.ext_iff.mp hsa).2 (x := (↑x : H)) (hf := hxfd) (hg := x.property),
        LinearPMap.toFun_eq_coe]
      congr
    rw [← hspec]
    show @inner ℂ H _ (↑x : H) (f.toFun ⟨v, hv⟩) = @inner ℂ H _ (f.toFun x) (↑v)
    rw [LinearPMap.toFun_eq_coe, ← hfa, hval]

/-! ### Single-valuedness of the closed graph, from closability -/

/-- **Closability is single-valuedness of the closed graph.** This is precisely the
hypothesis `Submodule.toLinearPMap` requires: a point of the closed graph with
zero first coordinate has zero second coordinate. -/
lemma isClosable_single_valued {T : UnboundedOperator H} (hT : T.IsClosable)
    (x : H × H) (hx : x ∈ T.graph.topologicalClosure) (hx1 : x.fst = 0) : x.snd = 0 := by
  apply hT x.snd
  have hmem : x ∈ closure (T.graph : Set (H × H)) := by
    rw [← Submodule.topologicalClosure_coe]; exact hx
  have heq : ((0 : H), x.snd) = x := by rw [← hx1]
  rwa [heq]

/-! ### Density of the closure domain -/

/-- The domain of the closure (the projection of the closed graph) is dense — it
contains the already-dense `T.domain`. (Closability is not needed: the projected
domain always contains `T.domain`.) -/
lemma closure_domain_dense (T : UnboundedOperator H) :
    Dense ((T.graph.topologicalClosure.toLinearPMap).domain : Set H) := by
  rw [Submodule.toLinearPMap_domain]
  refine T.domain_dense.mono ?_
  intro x hx
  rw [SetLike.mem_coe] at hx ⊢
  rw [Submodule.mem_map]
  exact ⟨(x, T.toFun ⟨x, hx⟩),
    Submodule.le_topologicalClosure _ ⟨⟨x, hx⟩, rfl⟩, rfl⟩

/-! ### The closure -/

/-- **The closure `T̄` of an unbounded operator.** Its domain is the projection of
the topological closure of `T`'s graph, and its action is read off that closed
graph. Following Mathlib's `Submodule.toLinearPMap`, the construction is total; its
*defining property* `closure_graph` (the graph really is the topological closure)
holds exactly when `T` is closable (`closure_graph` takes `T.IsClosable`). For a
non-closable `T` the closed graph is multivalued and `toLinearPMap` falls back to
the zero action — which is why the good theorems below are gated on closability. -/
noncomputable def closure (T : UnboundedOperator H) : UnboundedOperator H :=
  ofLinearPMap (T.graph.topologicalClosure).toLinearPMap (closure_domain_dense T)

/-- **The closure's graph is the topological closure of `T`'s graph** — the
defining property of `T̄`, valid because `T` is closable (single-valued closed
graph). -/
lemma closure_graph {T : UnboundedOperator H} (hT : T.IsClosable) :
    ((closure T).graph : Set (H × H)) = _root_.closure (T.graph : Set (H × H)) := by
  rw [closure, ofLinearPMap_graph,
    Submodule.toLinearPMap_graph_eq _ (isClosable_single_valued hT),
    Submodule.topologicalClosure_coe]

/-- **The closure of a closable operator is a closed operator.** -/
lemma closure_isClosed {T : UnboundedOperator H} (hT : T.IsClosable) :
    (closure T).IsClosed := by
  rw [UnboundedOperator.IsClosed, closure_graph hT]
  exact isClosed_closure

/-- **The closure extends `T`.** Every graph point of `T` is a graph point of `T̄`. -/
lemma closure_isExtension {T : UnboundedOperator H} (hT : T.IsClosable) :
    (closure T).IsExtensionOf T := by
  rw [UnboundedOperator.IsExtensionOf, closure_graph hT]
  exact subset_closure

/-! ### Minimality, closability-from-extension, idempotence, and the link to
essential self-adjointness -/

/-- A graph contains no nonzero vertical pair over the origin: `(0, y)` in a graph
forces `y = 0` (graphs are single-valued and linear). -/
lemma graph_zero_snd {S : UnboundedOperator H} {y : H}
    (h : ((0 : H), y) ∈ S.graph) : y = 0 := by
  obtain ⟨x, hx⟩ := h
  have hx1 : (↑x : H) = 0 := congrArg Prod.fst hx
  have hx2 : S.toFun x = y := congrArg Prod.snd hx
  rw [← hx2, Submodule.coe_eq_zero.mp hx1, map_zero]

/-- **A closed extension certifies closability.** If a *closed* operator `S`
extends `T`, then `T` is closable — its closed graph is single-valued because it
sits inside the (single-valued) graph of `S`. -/
lemma isClosable_of_closed_extension {T S : UnboundedOperator H}
    (hSc : S.IsClosed) (hSe : S.IsExtensionOf T) : T.IsClosable := by
  intro y hy
  have hmem : ((0 : H), y) ∈ (S.graph : Set (H × H)) := closure_minimal hSe hSc hy
  exact graph_zero_snd (SetLike.mem_coe.mp hmem)

/-- **The closure is the smallest closed extension.** Any closed operator `S` that
extends `T` also extends `T̄` — `T̄` is the minimal closed extension. -/
lemma closure_isMinimal {T S : UnboundedOperator H}
    (hSc : S.IsClosed) (hSe : S.IsExtensionOf T) : S.IsExtensionOf (closure T) := by
  rw [UnboundedOperator.IsExtensionOf,
    closure_graph (isClosable_of_closed_extension hSc hSe)]
  exact closure_minimal hSe hSc

/-- **The closure is idempotent (at the level of graphs).** A closed operator is
its own closure, so closing twice is closing once. -/
lemma closure_idempotent_graph {T : UnboundedOperator H} (hT : T.IsClosable) :
    ((closure (closure T)).graph : Set (H × H)) = ((closure T).graph : Set (H × H)) := by
  rw [closure_graph (closure_isClosed hT).isClosable]
  exact (closure_isClosed hT).closure_eq

/-- **The closure is idempotent.** Closing twice equals closing once
(`closure (closure T) = closure T`) — a closed operator is its own closure. -/
lemma closure_closure_eq {T : UnboundedOperator H} (hT : T.IsClosable) :
    closure (closure T) = closure T :=
  UnboundedOperator.ext (closure_idempotent_graph hT)

/-- **A closed operator is its own closure.** -/
lemma closure_eq_self {T : UnboundedOperator H} (hT : T.IsClosed) :
    closure T = T :=
  UnboundedOperator.ext (by rw [closure_graph hT.isClosable]; exact hT.closure_eq)

/-- **If the closure is self-adjoint, `T` is essentially self-adjoint** — the
practically useful direction (one builds `T` on a convenient symmetric core and
shows `T̄` is self-adjoint). The concrete `closure T` of s591 serves as the
witness `T_bar` in the abstract `IsEssSelfAdjoint` definition: it is closed
(`closure_isClosed`), extends `T` (`closure_isExtension`), is the minimal such
(`closure_isMinimal`), and — by hypothesis — self-adjoint. -/
theorem isEssSelfAdjoint_of_closure_isSelfAdjoint {T : UnboundedOperator H}
    (hT : T.IsClosable) (hsa : (closure T).IsSelfAdjoint) : T.IsEssSelfAdjoint :=
  ⟨closure T, closure_isClosed hT, closure_isExtension hT,
    fun _ hSc hSe => closure_isMinimal hSc hSe, hsa⟩

/-- **If `T` is essentially self-adjoint, its closure is self-adjoint.** The
abstract minimal closed self-adjoint extension `T_bar` of `IsEssSelfAdjoint`
*coincides* with the concrete `closure T`: each is a minimal closed extension of
`T`, so by mutual minimality their graphs agree, hence (by `ext`) the operators
agree — and `T_bar` is self-adjoint. This is what makes the abstract existential
in `IsEssSelfAdjoint` pin down the one concrete operator `closure T`. -/
theorem isSelfAdjoint_closure_of_isEssSelfAdjoint {T : UnboundedOperator H}
    (hess : T.IsEssSelfAdjoint) : (closure T).IsSelfAdjoint := by
  obtain ⟨Tbar, hTbar_closed, hTbar_ext, hTbar_min, hTbar_sa⟩ := hess
  have hT : T.IsClosable := isClosable_of_closed_extension hTbar_closed hTbar_ext
  -- closure T extends Tbar: Tbar is minimal and closure T is a closed extension of T
  have h1 : (Tbar.graph : Set (H × H)) ⊆ ((closure T).graph : Set (H × H)) :=
    hTbar_min (closure T) (closure_isClosed hT) (closure_isExtension hT)
  -- Tbar extends closure T: closure T is minimal and Tbar is a closed extension of T
  have h2 : ((closure T).graph : Set (H × H)) ⊆ (Tbar.graph : Set (H × H)) :=
    closure_isMinimal hTbar_closed hTbar_ext
  have heq : closure T = Tbar := UnboundedOperator.ext (Set.Subset.antisymm h2 h1)
  rw [heq]; exact hTbar_sa

/-- **Essential self-adjointness ⇔ the closure is self-adjoint** (for closable
`T`) — the standard characterization, with the *concrete* `closure T` on the
right-hand side. -/
theorem isEssSelfAdjoint_iff_closure_isSelfAdjoint {T : UnboundedOperator H}
    (hT : T.IsClosable) : T.IsEssSelfAdjoint ↔ (closure T).IsSelfAdjoint :=
  ⟨isSelfAdjoint_closure_of_isEssSelfAdjoint, isEssSelfAdjoint_of_closure_isSelfAdjoint hT⟩

#check @ofLinearPMap_adjointDomain_eq
#check @ofLinearPMap_adjoint_choose_eq
#check @ofLinearPMap_isSelfAdjoint

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s591): the operator-closure construction is
-- entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.ofLinearPMap
assert_no_sorry UnboundedOperator.ofLinearPMap_graph
assert_no_sorry UnboundedOperator.ofLinearPMap_adjointDomain_eq
assert_no_sorry UnboundedOperator.ofLinearPMap_adjoint_choose_eq
assert_no_sorry UnboundedOperator.ofLinearPMap_isSelfAdjoint
assert_no_sorry UnboundedOperator.isClosable_single_valued
assert_no_sorry UnboundedOperator.closure_domain_dense
assert_no_sorry UnboundedOperator.closure
assert_no_sorry UnboundedOperator.closure_graph
assert_no_sorry UnboundedOperator.closure_isClosed
assert_no_sorry UnboundedOperator.closure_isExtension
assert_no_sorry UnboundedOperator.graph_zero_snd
assert_no_sorry UnboundedOperator.isClosable_of_closed_extension
assert_no_sorry UnboundedOperator.closure_isMinimal
assert_no_sorry UnboundedOperator.closure_idempotent_graph
assert_no_sorry UnboundedOperator.isEssSelfAdjoint_of_closure_isSelfAdjoint
assert_no_sorry UnboundedOperator.isSelfAdjoint_closure_of_isEssSelfAdjoint
assert_no_sorry UnboundedOperator.isEssSelfAdjoint_iff_closure_isSelfAdjoint
assert_no_sorry UnboundedOperator.closure_closure_eq
assert_no_sorry UnboundedOperator.closure_eq_self
end PhysProof
-- ============================================================
