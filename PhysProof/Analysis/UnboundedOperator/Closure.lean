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
import PhysProof.Analysis.UnboundedOperator.Basic
import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.LinearAlgebra.LinearPMap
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

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s591): the operator-closure construction is
-- entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.ofLinearPMap
assert_no_sorry UnboundedOperator.ofLinearPMap_graph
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
