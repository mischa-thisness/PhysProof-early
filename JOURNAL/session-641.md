# Session 641 — 2026-06-07

> **Autonomous 24h loop, iteration 28.** The lighter route I flagged in s640 was real:
> **operator closedness for free from s634.** `M_φ`, `Q`, and the gapped operator are **closed**
> (real symbol), PROVEN, axiom-clean — an ~8-line proof reusing self-adjointness, not the heavy
> from-scratch subsequence argument. The gateway to the spectral decomposition.

**Act 1 — What happened**

## Goal

s640 named operator closedness as the next infrastructure and flagged an open question: is there a
*lighter* route than the from-scratch graph-closedness build (which needs L²-convergence → a.e.-
convergent-subsequence)? Goal: find and take it. The answer was yes, and it had been sitting in s634
the whole time.

## What we proved (closed — sorry-free, axiom-clean)

- **`unbdMulUO_isClosed`** (in `UnboundedMultiplicationSpectrum.lean`) — for a real symbol,
  `(unbdMulUO hφ).IsClosed`. Proof: a real symbol makes `M_φ` self-adjoint (s634's
  `unbdMulOp_isSelfAdjoint`); every self-adjoint `LinearPMap` has a closed graph (Mathlib
  `IsSelfAdjoint.isClosed`); and the in-house `UnboundedOperator.IsClosed` *is* that same
  graph-closedness, transported through `ofLinearPMap_graph`.
- **`positionOperator_isClosed`** and **`gappedOperator_isClosed`** — the concrete operators are
  closed (real symbols), two-line corollaries.

All `assert_no_sorry`-guarded; both concrete results axiom-clean `[propext, Classical.choice,
Quot.sound]` (`#print axioms`). Full `lake build` green (8599 jobs). Open count unchanged.

## The lighter route, found

The s640 open question assumed closedness wanted a fresh-context measure-theory build. It did not —
for a **real** symbol. The from-scratch subsequence argument is only needed for a *complex* symbol
(where `M_φ` is not self-adjoint). For real `φ` — which covers `Q` (`ofReal`) and the gapped operator
(`ofReal ∘ g`) — closedness is downstream of self-adjointness, which s634 already proved. This is
both the *"change the representation, not the force"* koan (the result wasn't a wall, it was a wall in
the from-scratch representation) and the *"dependency I narrate"* koan from yesterday's distillation:
I had narrated closedness as needing new infrastructure; the math had a much shorter edge.

**Act 2 — How it was done**

## How it was done

Three facts line up by *defeq*: `UnboundedOperator.IsClosed T := IsClosed (T.graph)`,
`LinearPMap.IsClosed f := IsClosed (f.graph)`, and `ofLinearPMap_graph : (ofLinearPMap f hd).graph =
f.graph`. So `(unbdMulUO hφ).IsClosed` `change`s to `IsClosed ((unbdMulOp φ).graph)` =
`(unbdMulOp φ).IsClosed`, which `(unbdMulOp_isSelfAdjoint hφ hreal).isClosed` supplies. The corollaries
discharge `hreal` with `Complex.conj_ofReal` (via `simp`).

## What worked / what didn't

- **Worked: a 5-minute probe before building.** A `#check`/`example` scratch confirmed
  `IsSelfAdjoint.isClosed` is reachable and `unbdMulUO hφ = ofLinearPMap … = rfl` before I wrote a
  line of the real proof — so the ~8-line proof landed first try (modulo a `show`→`change`).
- **Worked: dot notation disambiguates the two `IsClosed`.** `(unbdMulOp φ).IsClosed` resolves to
  `LinearPMap.IsClosed` (by the term's type), `(unbdMulUO hφ).IsClosed` to the in-house one — no
  `_root_` gymnastics needed for `IsClosed` here (unlike the `IsClosed`/`closure` *set* collisions in
  s637).
- **Didn't: nothing of substance** — the only nit was the goal-unfolding `show` → `change`.

## Proof patterns discovered (reusable)

- **Closedness from self-adjointness, transported through the graph bridge.** For any operator built
  as `ofLinearPMap f hd` with `f` self-adjoint: `IsClosed` is `(IsSelfAdjoint.isClosed hf)` after a
  `change` + `ofLinearPMap_graph` rewrite. The in-house and Mathlib closedness are the *same* graph
  property; the bridge is one rewrite.
- **Probe reachability + the defining `rfl` before writing the proof.** For a short proof that hinges
  on a defeq chain, a scratch `example … := rfl` confirms the chain holds before committing.

## Difficulty calibration

- `unbdMulUO_isClosed`: rated HARD (s640: "fresh-context subsequence build"), actually EASY — an
  8-line reuse of s634 self-adjointness; the subsequence argument is only the complex-symbol fallback.
- `gappedOperator_isClosed`: rated TRIVIAL, actually TRIVIAL — `conj_ofReal` via `simp` discharges
  `hreal` (same for `positionOperator_isClosed`).
- `unbdMulUO_isClosed` proof: rated FIDDLY (defeq chain), actually FIRST-TRY — a scratch `… := rfl`
  confirmed the `unbdMulUO = ofLinearPMap` chain before writing; only a `show`→`change` nit remained.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VIII — a self-adjoint operator is
  closed (its graph is the orthogonal complement structure the adjoint inherits). Mathlib's
  `IsSelfAdjoint.isClosed` / `adjoint_isClosed` are exactly this; this session transports it to the
  in-house `UnboundedOperator` via the graph equality.

## Formalization insights

- When two libraries define the "same" property (here, two `IsClosed`s, both = graph-closedness), a
  single `graph`-equality lemma (`ofLinearPMap_graph`) is the entire bridge — the rest is `change` +
  defeq. Building the bridge *once* (s-Closure.lean) pays off every time the two frameworks meet.

## In plain language
Picture an operator's "graph" as the full plot of every input paired with its output, drawn as a shape on a page. Calling the operator "closed" means that shape leaves no gap at its edge: if a trail of plotted points creeps toward some spot, that spot is already part of the shape, like a fenced field that includes its own boundary instead of having a slit where points could leak out. This session showed three such operators are fenced-in, not by re-surveying the whole field from scratch (the hard route, only needed for messier "complex" cases), but by noticing an earlier session had already built exactly that fence under a different name (self-adjointness) — two teams had traced the same boundary on two different maps, and lining the maps up took a single matching mark.
Analogy confidence: 80/100

## How this connects to the mass gap

Closedness is the precondition for the in-house `spectrum_eq_union` (point ⊔ continuous ⊔ residual).
The gapped operator is now closed, so its **full spectral decomposition** is in reach: with
`pointSpectrum = {0}` (s639) and residual empty (for self-adjoint), `continuousSpectrum = [Δ, ∞)` —
the complete vacuum + gap + continuum decomposition the mass-gap shape calls for. This iteration is
the last structural prerequisite for that picture.

## What should happen next

- **`continuousSpectrum(gapped) = [Δ, ∞)` via `spectrum_eq_union`** — now have closedness; still need
  `residualSpectrum = ∅`, which `residualSpectrum_empty_of_isSelfAdjoint` gives *if* the
  `UnboundedOperator.IsSelfAdjoint` predicate can be bridged from the `LinearPMap` self-adjointness
  (the next small bridge to build) — or a direct argument.
- **General complex-symbol closedness** (`unbdMulUO_isClosed` without `hreal`) — the from-scratch
  subsequence argument, for completeness.
- **The momentum operator**, or **a `Validation/` frontier channel**.

## Open questions

- Is `UnboundedOperator.IsSelfAdjoint (unbdMulUO hφ)` bridgeable from `LinearPMap.IsSelfAdjoint
  (unbdMulOp φ)` as cheaply as closedness was (a graph/adjoint-domain equality), or does the in-house
  `IsSelfAdjoint` definition diverge enough to need real work? That bridge unlocks both
  `residualSpectrum = ∅` and `spectrum_real` for the concrete operators.

## Sorry status changes

**±0 open** — no sorries added; all three theorems born sorry-free. Open count unchanged; three new
genuine theorems added to the done set.

## Session audit

- Build: green; all three files build with **zero sorries** and zero own warnings (`show`→`change`);
  all three theorems `assert_no_sorry`-guarded; both concrete results axiom-clean (`#print axioms`).
  Full `lake build` 8599 jobs.
- Honesty: scope named precisely — closedness via self-adjointness covers **real** symbols only; the
  general complex-symbol case (needing the subsequence argument) is carried forward, not claimed.
- Budget: `ok · full speed`; took the low-risk short route appropriate to a long context (the koan
  from s640 applied: I did the lighter version of the next step, not the heavy one).
- Commit: 1a1e8c3c0.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean` (+ `unbdMulUO_isClosed`)
- `PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean` (+ `positionOperator_isClosed`)
- `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean` (+ `gappedOperator_isClosed`)

## Activity log highlights

`unbdMulUO_isClosed` **PROVEN** axiom-clean (1a1e8c3c0) — `M_φ`, `Q`, and the gapped operator are
closed (real symbol), an ~8-line reuse of s634 self-adjointness (`IsSelfAdjoint.isClosed` + the
`ofLinearPMap_graph` bridge), not the heavy from-scratch subsequence argument. Answers s640's "lighter
route?" question. The gateway to `spectrum_eq_union`. Live-feed: connection emitted. Next:
`continuousSpectrum` via the decomposition (needs a self-adjointness bridge for residual = ∅).
