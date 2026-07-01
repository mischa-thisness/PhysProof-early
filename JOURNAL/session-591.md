# Session 591 — the operator closure `T̄`, the infrastructure that wasn't there

## Goal

Iteration 4. The open-sorry pool stays dry; this iteration builds the genuine
charter blocker that s588 named: the **closure `T̄` of a closable unbounded
operator**, as a constructible `UnboundedOperator`. `Basic.lean` had the
*predicates* `IsClosed` / `IsClosable` / `IsCore` / `IsExtensionOf` but never the
*construction* — so s588's honest full-spectrum statement `σ(T̄) = closure σₚ(T)`
had no `T̄` to refer to.

## What we proved

New module `PhysProof/Analysis/UnboundedOperator/Closure.lean` (8 sorry-free
defs/lemmas, **no axiom beyond the standard three**):

- **`ofLinearPMap`** — bridge: a Mathlib `LinearPMap` with *dense* domain is an
  `UnboundedOperator` (+ `ofLinearPMap_domain`, `ofLinearPMap_toFun`,
  `ofLinearPMap_graph` showing the project graph = `LinearPMap.graph`).
- **`isClosable_single_valued`** — `T.IsClosable` is *exactly* the
  single-valuedness `Submodule.toLinearPMap` needs: a closed-graph point with
  zero first coordinate has zero second coordinate.
- **`closure_domain_dense`** — the projected domain of the closed graph is dense
  (it contains the dense `T.domain`; closability not even needed here).
- **`closure`** — `T̄`, total à la Mathlib's `toLinearPMap` (junk zero-action off
  the closable case), built as `(T.graph.topologicalClosure).toLinearPMap`
  bridged to `UnboundedOperator`.
- **`closure_graph`** — the defining property: `(T̄).graph = closure(T.graph)`
  (the topological closure of the graph), valid because `T` is closable.
- **`closure_isClosed`** — `T̄` is a closed operator (`isClosed_closure`).
- **`closure_isExtension`** — `T̄` extends `T` (`subset_closure`).

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` (the `Classical`
enters through `toLinearPMap`'s decidable branch). No PhysProof axioms.

## What worked / what didn't

- **Worked — recon found the lever.** The feared hard step (constructing a
  `LinearMap` from a single-valued closed graph via choice + linearity) is
  *already in Mathlib*: `Submodule.toLinearPMap` does it, and
  `toLinearPMap_graph_eq` certifies its graph. The whole closure became a ~120-
  line reuse instead of a ~300-line from-scratch build. The single greatest
  predictor of effort this session was the 30-minute API recon.
- **The `IsClosable` ⇔ single-valued match.** The project's `IsClosable`
  (`(0,y) ∈ closure(graph) → y = 0`) is *definitionally* the hypothesis
  `toLinearPMap_graph_eq` wants (`∀ x ∈ g, x.1 = 0 → x.2 = 0` for
  `g = topologicalClosure(graph)`, since `topologicalClosure_coe` identifies the
  carrier with `closure(graph)`). The bridge was a coincidence of good
  definitions in `Basic.lean` (s-early) and Mathlib.
- **Didn't (twice, both mechanical):** (1) a *name collision* — inside the
  `UnboundedOperator` namespace, after `def closure`, the bare `closure` resolves
  to my operator-closure, not the topological `_root_.closure`; the
  `closure_graph` statement had to spell out `_root_.closure`. (Telltale: the
  lemma `isClosable_single_valued`, written *before* the def, compiled fine
  because the forward reference still resolved to `_root_.closure`.) (2) `hT`
  was unused in the `closure` body — Mathlib's `toLinearPMap` is total and
  re-derives single-valuedness internally, so I made `closure` total too and
  gated only the theorems on `IsClosable` (matching the Mathlib idiom).

## Proof patterns discovered

- **Bridge to Mathlib's `LinearPMap` instead of re-deriving.** An in-house
  "operator with a domain" type (`UnboundedOperator`) can borrow Mathlib's
  `LinearPMap` machinery wholesale via a thin `ofLinearPMap` bridge + a
  graph-correspondence lemma. The hard analysis (single-valued-graph → linear
  map) is then Mathlib's, not ours. This is the charter's "Mathlib is a peer"
  posture at its best — reuse the lemma, build the wrapper.
- **`IsClosable` is `toLinearPMap`'s hypothesis.** Whenever a predicate says "the
  closed graph is single-valued," it is the exact precondition of
  `Submodule.toLinearPMap_graph_eq` — connect them directly.

## Difficulty calibration

Rated hard, actually beaten (start of session: "hard, ~200–300 LOC, real risk of a partial
landing"; matched-then-beaten) — once recon surfaced `toLinearPMap`, it
was a clean ~120-line build with two mechanical fixes. The difficulty estimate
was right *before* the API recon and wrong after; the recon was the whole game.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.1 —
  closed and closable operators, the closure `T̄` as the operator whose graph is
  the closure of `Γ(T)`; closability ⇔ the closed graph is a graph (single-valued).
- Mathlib's `LinearPMap` / `Submodule.toLinearPMap` (Lean community) — the
  graph-to-partial-map construction reused here.

## In plain language
Picture a rule plotted as dots on graph paper: for each allowed input you have marked where it lands. 'Closing' the rule means also inking in every point the dots pile up against at their edges, completing the sketch to include its own boundary. That completed sketch counts as a genuine rule only if it still passes the vertical-line test — no single input ending up over two different marks — and that 'no double values' guarantee is precisely the 'closable' condition this session hinges on. The work built the machinery to actually construct that boundary-completed rule, and rather than drawing the edge-filling from scratch it reused a ready-made tool (Mathlib's partial-map builder) that performs the delicate join for you.
Analogy confidence: 80/100

## How this connects to the bigger picture

This is the missing rung between s588's *point* spectrum and the *full* spectrum.
s588 established `σₚ(D) = {λₖ}` for the diagonal operator on its finite-support
core, and documented that the full `σ(D̄) = closure{λₖ}` is a fact about the
**closure** `D̄`, not the bare core — and that `D̄` did not yet exist. Now it does:
for any closable `T`, `closure T` is a genuine closed `UnboundedOperator`
extending `T`. The Yang–Mills Hamiltonian, the number operator, every essentially
self-adjoint operator the project builds — their self-adjoint realizations are
closures, and the spectral pipeline (resolvent, PVM, Stone) ultimately runs on
the closed operator. This is plumbing, but it is load-bearing plumbing on the
critical path.

## What should happen next

- **The full spectrum of the diagonal operator** is now buildable: `D` is
  essentially self-adjoint (s585), so `D̄ = closure D` is self-adjoint; construct
  the bounded resolvent `(D̄ − z)⁻¹` (diagonal `1/(λₖ − z)` for
  `z ∉ closure{λₖ}`) and conclude `σ(D̄) = closure{λₖ}` — the honest full spectrum
  s588 deferred.
- **`closure` minimality / `IsCore`**: `T.domain` is a core for `T̄`
  (`closure_isExtension` is half of it); the converse minimality (`T̄` is the
  *smallest* closed extension) is the natural companion theorem.
- **`closure` idempotence**: `closure (closure T) = closure T` for closable `T`
  (a closed operator is its own closure) — clean follow-on via `closure_eq`.

## Open questions

- Should `closure` be gated on `IsClosable` (honest precondition, but unused in
  the body and so a lint nuisance) or total (Mathlib idiom, but allows a junk
  "closure" of a non-closable operator)? Chose total + gated theorems, matching
  `Submodule.toLinearPMap`. The honest reading: `closure T` is only *meaningful*
  under `IsClosable`, and every theorem that says something true about it asks
  for `IsClosable` explicitly.

## Sorry status changes

None. 8 new sorry-free defs/lemmas; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/Closure.lean` (new, 8 defs/lemmas)
- `PhysProof.lean` (aggregator import)

## Session audit

- Full build: green (8568 jobs).
- `assert_no_sorry` guards on all 8 declarations.
- `#print axioms`: clean (standard three only).

## Activity log highlights

scope the closure blocker → recon finds `Submodule.toLinearPMap` → ~120-line
bridge+construction → name-collision + unused-hT fixes → green + axiom-clean.
