# LinearPMap Alignment Analysis

**Date:** 2026-03-12
**Status:** Research complete, recommendation ready
**Context:** Phase audit Batch 3 — should PhysProof's `UnboundedOperator` wrap, align with, or stay separate from Mathlib's `LinearPMap`?

## 1. Structure Comparison

### PhysProof `UnboundedOperator` (Basic.lean)

```lean
structure UnboundedOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  domain : Submodule ℂ H
  domain_dense : Dense (domain : Set H)
  toFun : domain →ₗ[ℂ] H
```

Three fields: domain submodule, density proof, linear map on domain.

### Mathlib `LinearPMap` (LinearAlgebra/LinearPMap.lean)

```lean
structure LinearPMap (R : Type u) [Ring R] (E : Type v) [AddCommGroup E]
    [Module R E] (F : Type w) [AddCommGroup F] [Module R F] where
  domain : Submodule R E
  toFun : domain →ₗ[R] F
```

Two fields: domain submodule, linear map on domain. No density requirement. Works over any ring R, between any two module types E and F.

### Key structural difference

`UnboundedOperator` = `LinearPMap` + density condition + specialization to `ℂ`, inner product spaces, and `E = F = H`.

## 2. What Mathlib Already Has for LinearPMap

### Core algebraic API (LinearAlgebra/LinearPMap.lean)
- `SemilatticeInf` and `OrderBot` instance (partial order by graph inclusion)
- Extension operations: `sup`, `sSup`, `supSpanSingleton`
- Algebraic operations: `Zero`, `Add`, `Sub`, `Neg`, `SMul`
- Composition: `comp`, `coprod`, `domRestrict`, `codRestrict`
- **Graph** as a submodule of `E × F`, with extensive API
- `eq_of_eq_graph`: equality from graph equality (PhysProof has this as `sorry`)
- `inverse`: graph-based inverse
- Conversion from/to `LinearMap` and `Submodule` graphs

### Topological/closed operator API (Topology/Algebra/Module/LinearPMap.lean)
- `IsClosed`: graph is closed — **identical definition to PhysProof**
- `IsClosable`: closure of graph is a graph — **more general than PhysProof** (PhysProof uses the `(0,y) ∈ closure ⟹ y = 0` characterization; Mathlib defines it as existence of a `LinearPMap` whose graph equals the topological closure)
- `closure`: the closed extension (or `f` itself if not closable)
- `HasCore`: a submodule is a core — **Mathlib has this as a structure** with `le_domain` and `closure_eq`; PhysProof defines `IsCore` differently (closure of restricted graph = full graph)
- `closureHasCore`: domain of `f` is a core of `f.closure`
- `IsClosed.isClosable`: closed implies closable — **PhysProof proved this directly; Mathlib has it too**
- Inverse closedness, closure-inverse commutativity

### Adjoint and self-adjointness (Analysis/InnerProductSpace/LinearPMap.lean)
- `IsFormalAdjoint T S`: `∀ x y, ⟪T x, y⟫ = ⟪x, S y⟫` — PhysProof calls this `IsSymmetric` when `T = S`
- `adjointDomain`: domain of adjoint, defined via continuity of `y ↦ ⟪y, Tx⟫` — PhysProof uses the equivalent Riesz-representative characterization
- `adjoint` (denoted `T†`): the adjoint operator — **does not require closability as a hypothesis** (uses junk value pattern: zero map if domain not dense)
- `adjoint_isFormalAdjoint`: `T†` is a formal adjoint of `T`
- `IsFormalAdjoint.le_adjoint`: formal adjoints are contained in the adjoint
- `adjoint_isClosed`: adjoint is closed — **PhysProof proved this independently**
- `IsSelfAdjoint` via `Star` instance: `A† = A` — **cleaner than PhysProof's 2-part definition**
- `IsSelfAdjoint.dense_domain`: self-adjoint implies dense domain
- `IsSelfAdjoint.isClosed`: self-adjoint implies closed
- Adjoint-graph relationship: `T†.graph = T.graph.adjoint` (submodule adjoint via orthogonal complement)
- `ContinuousLinearMap.toPMap_adjoint_eq_adjoint_toPMap_of_dense`: bounded and unbounded adjoint coincide

### What Mathlib does NOT have for LinearPMap
- `IsSymmetric` (as a standalone predicate, though `IsFormalAdjoint T T` when `E = F` is equivalent)
- `IsEssSelfAdjoint` (essentially self-adjoint)
- Spectrum, resolvent set, resolvent operator for `LinearPMap`
- Spectral measures, spectral theorem
- Stone's theorem
- C₀-semigroups / Hille-Yosida
- Hellinger-Toeplitz theorem
- Any physics-specific constructions

## 3. Detailed API Overlap

| Concept | PhysProof (`UnboundedOperator`) | Mathlib (`LinearPMap`) | Status |
|---------|-------------------------------|----------------------|--------|
| Structure | `domain + domain_dense + toFun` | `domain + toFun` | PhysProof adds density |
| Graph | Hand-built submodule | `f.toFun.graph.map ...` | Mathlib more compositional |
| Graph equality → operator equality | `sorry` | `eq_of_eq_graph` (proven) | Mathlib proven |
| `IsClosed` | Same definition | Same definition | Identical |
| `IsClosable` | `∀ y, (0,y) ∈ closure G → y = 0` | `∃ f', closure G = f'.graph` | Equivalent, Mathlib more general |
| `IsClosed.isClosable` | Proven | Proven | Both done |
| Core | `IsCore` (closure of restricted graph = graph) | `HasCore` structure (`le_domain` + `closure_eq`) | Mathlib slightly different formulation |
| Restriction | `restrict` | `domRestrict` | Same concept |
| Extension ordering | `IsExtensionOf` (set inclusion of graphs) | `≤` with full `SemilatticeInf` | Mathlib richer |
| Adjoint domain | Riesz-representative formulation | Continuity formulation | Mathematically equivalent |
| Adjoint operator | Requires `IsClosable` hypothesis | Junk value pattern (no hypothesis) | Mathlib more ergonomic |
| `IsSelfAdjoint` | 2-part: domain equality + value agreement | `A† = A` via `Star` instance | Mathlib cleaner |
| `adjoint_isClosed` | Proven (intersection of closed sets) | Proven (orthogonal complement) | Both done, different proofs |
| `IsSelfAdjoint.isClosed` | `sorry` (depends on sorry'd adjoint) | Proven | Mathlib done |
| `IsSelfAdjoint.isSymmetric` | Proven | Not stated (but trivial from `IsFormalAdjoint`) | PhysProof has it |
| `ofContinuousLinearMap` | Domain = ⊤ | `LinearMap.toPMap` | Same idea |
| Spectrum/resolvent | Defined | Not in Mathlib | PhysProof only |
| Spectral measures | Defined (skeleton) | Not in Mathlib | PhysProof only |
| Stone's theorem | Defined (skeleton) | Not in Mathlib | PhysProof only |

## 4. Duplication Assessment

PhysProof has **reimplemented from scratch** the following things that Mathlib already provides:

1. **Graph definition and API** — PhysProof's `graph` is a hand-rolled submodule; Mathlib's uses `f.toFun.graph.map` and has 30+ lemmas
2. **`IsClosed` definition** — identical, but PhysProof can't access Mathlib's topological closure API on it
3. **`IsClosable` definition** — different formulation, same math; Mathlib has closure construction, uniqueness, monotonicity
4. **`IsClosed.isClosable`** — both proved, PhysProof could have used Mathlib's
5. **`adjointDomain`** — equivalent formulations, duplicated work
6. **`adjoint`** — PhysProof requires closability hypothesis; Mathlib's junk-value approach is strictly more convenient
7. **`adjoint_isClosed`** — both proved via different strategies
8. **`IsSelfAdjoint` and `IsSelfAdjoint.isClosed`** — Mathlib has this proven; PhysProof's is sorry'd and the definition is more awkward

PhysProof has sorry'd `ext` (graph equality → operator equality) which Mathlib has fully proven.

## 5. Recommendation: **WRAP**

**Define `UnboundedOperator` as a `LinearPMap` with a density condition.**

### Proposed definition

```lean
/-- An unbounded linear operator on a Hilbert space is a partially defined
linear map with dense domain. -/
structure UnboundedOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  toPMap : H →ₗ.[ℂ] H
  domain_dense : Dense (toPMap.domain : Set H)
```

Or, even more idiomatically, as a predicate/subtype:

```lean
/-- A `LinearPMap` has dense domain. -/
def LinearPMap.HasDenseDomain (f : E →ₗ.[𝕜] F) : Prop :=
  Dense (f.domain : Set E)

/-- An unbounded operator is a `LinearPMap` with dense domain. -/
abbrev UnboundedOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] :=
  { f : H →ₗ.[ℂ] H // f.HasDenseDomain }
```

### Rationale

1. **Eliminate duplication.** PhysProof currently has ~230 lines of Basic.lean + ~275 lines of Adjoint.lean that largely reimplement what Mathlib already has proven. The `graph` definition, `eq_of_eq_graph` (sorry'd in PhysProof), `IsClosed`, `IsClosable`, `adjoint`, `adjoint_isClosed`, `IsSelfAdjoint.isClosed` are all done in Mathlib.

2. **Kill sorry's for free.** The following PhysProof sorry's become trivial or disappear:
   - `UnboundedOperator.ext` (graph equality → equality): use `LinearPMap.eq_of_eq_graph`
   - `IsSelfAdjoint.isClosed`: use Mathlib's `IsSelfAdjoint.isClosed`
   - `adjoint.domain_dense` (D(T*) is dense when T closable): this is the only genuinely hard sorry that wrapping doesn't immediately solve, but Mathlib's junk-value pattern for the adjoint sidesteps the issue entirely

3. **Inherit rich API.** The `SemilatticeInf`, `OrderBot`, `sup`, `sSup`, addition, subtraction, negation, scalar multiplication, inverse, closure, core — all come for free. PhysProof would need to build none of this.

4. **Mathlib's adjoint is better designed.** Mathlib's `adjoint` uses a junk-value pattern that doesn't require a closability hypothesis. PhysProof's `adjoint` requires `hclosable : T.IsClosable`, which creates a chicken-and-egg problem: you can't talk about `T†` without first proving closability, but many proofs about self-adjointness (which implies closability) need `T†`. Mathlib avoids this entirely.

5. **Mathlib's `IsSelfAdjoint` is cleaner.** `A† = A` via the `Star` instance is much more ergonomic than PhysProof's two-part definition with explicit domain equality + value agreement + `Classical.choose`.

6. **Future Mathlib compatibility.** If Mathlib's unbounded operator theory grows (spectrum, spectral theorem, etc.), PhysProof will be able to use it directly. If PhysProof builds something upstreamable, it's already in the right types.

### What PhysProof keeps building on top

Everything beyond Mathlib's current API remains PhysProof's contribution:
- `IsSymmetric` (can be defined as `IsFormalAdjoint T T` or keep as shorthand)
- `IsEssSelfAdjoint`
- Spectrum, resolvent, spectral decomposition for unbounded operators
- Spectral measures, spectral theorem
- Stone's theorem
- C₀-semigroups, Hille-Yosida
- Hellinger-Toeplitz
- All physics-layer definitions and theorems

### Migration cost

The refactor touches 6 files in `PhysProof/Analysis/UnboundedOperator/`:
- `Basic.lean`: Replace structure definition, delete hand-rolled graph/IsClosed/IsClosable/IsCore/ext/restrict/ofContinuousLinearMap, add convenience accessors
- `Adjoint.lean`: Delete `adjointDomain`, `adjoint`, `adjoint_isClosed`, redefine `IsSymmetric`/`IsSelfAdjoint`/`IsEssSelfAdjoint` in terms of Mathlib's API, keep `hellinger_toeplitz` and `le_adjoint_adjoint`
- `Spectrum.lean`: Change `T.domain` to `T.toPMap.domain` (or via coercion), `T.toFun` to `T.toPMap.toFun`; all definitions are PhysProof-original and stay
- `SpectralMeasure.lean`, `SpectralTheorem.lean`, `StonesTheorem.lean`, `Semigroup.lean`: Same field-access updates

Estimated effort: 1 session (2-4 hours). Most changes are mechanical (field access paths). The hard part is making sure Lean's type unifier handles the coercions smoothly.

### What NOT to do

- Do NOT use `abbrev` / subtype — the ergonomics of subtypes in Lean 4 are poor for heavy use. Use a wrapper structure with a `toPMap` field.
- Do NOT drop the density condition from the structure — it's mathematically essential for the adjoint to make sense, and carrying it as a hypothesis everywhere is worse.
- Do NOT try to upstream `UnboundedOperator` to Mathlib — Mathlib's design philosophy is to use `LinearPMap` + hypotheses, not wrapper types. PhysProof's wrapper is for PhysProof's convenience.

## 6. Summary

| Option | Verdict | Reason |
|--------|---------|--------|
| **Wrap** | **Recommended** | Eliminates ~500 lines of duplication, kills sorry's, inherits rich API |
| Align | Not recommended | Gets some naming benefits but still maintains parallel code |
| Keep separate | Not recommended | Actively harmful — maintaining two parallel implementations of the same math |
