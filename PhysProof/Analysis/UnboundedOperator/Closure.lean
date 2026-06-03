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
end PhysProof
-- ============================================================
