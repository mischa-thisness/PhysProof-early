# Session 620 — 2026-06-05

> **Autonomous 24h loop, iteration 7.** A proof iteration (the variety guard steered away
> from a third benchmark): the essential range is a **closed** set, hence the continuum
> multiplication operator's spectrum is closed — the intrinsic topological fact behind a
> fundamental spectral property, proved operator-free from the measure-theoretic symbol.

**Act 1 — What happened**

## Goal

Land a genuine proof (not a benchmark). After confirming charter-#1 (the unbounded-operator
spectral theorem) is a multi-session build and the flagged "doc drift" is really dated
snapshots, target the smallest genuinely-missing structural fact: closedness of `essRange`.

## What we proved

In `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean`:

- **`essRange_isClosed`** — `essRange φ μ` is closed, for **any** measurable `φ` and **any**
  measure `μ` (no operator, no `[IsFiniteMeasure]`). The complement is open: a `z` with a null
  near-level-set of radius `ε` keeps every `z'` within `ε/2` outside (radius `ε/2`, via the
  triangle inequality + `measure_mono_null`).
- **`mulL2_spectrum_isClosed`** — `σ(mulL2 φ)` is closed, read off `mulL2_spectrum` +
  `essRange_isClosed`: the standard bounded-operator spectral property for this operator.

Both axiom-clean `[propext, Classical.choice, Quot.sound]`; `assert_no_sorry`. The operator-free
`essRange_isClosed` is strictly more general than the operator corollary.

## What we advanced but didn't complete

Charter #1 (`make build-queue`) — "finish the unbounded-operator spectral theorem" — is
confirmed as the designated next **multi-session** build (the unbounded multiplication operator
`M_φ` on `L²(μ)`: its domain density needs an Lp-truncation + dominated-convergence build that
is not off-the-shelf). Deliberately scoped for sustained focus, not fragmented.

## What worked / what didn't

- **Worked: choosing the operator-free statement.** Proving `essRange_isClosed` directly (rather
  than `spectrum.isClosed` ∘ `mulL2_spectrum`) gave the stronger, reusable fact — closedness
  lives in the symbol, independent of the operator or finiteness.
- **Investigated and rejected (honestly):** (1) charter-#1 unbounded operator — multi-session,
  not a clean single lemma; (2) the flagged doc "drift" — it's in dated "session 580" snapshots,
  so bumping 3 numbers without redating would be *dishonest*; a full redate is a separate job.

## Proof patterns discovered (reusable)

- **Closedness of a "null-ball" set via the triangle inequality.** For a set defined by "every
  ε-ball has positive measure", the complement is open: shrink the witness radius by half and the
  smaller ball is contained in the original (`dist (φx) z ≤ dist (φx) z' + dist z' z`), so
  `measure_mono_null` carries the null property to neighbours. A clean topology+measure idiom.

## Difficulty calibration

- `essRange_isClosed`: rated EASY, actually EASY — reason: the `not_forall`/`Classical.not_imp`
  unpacking mirrors the file's `exists_ae_le_of_notMem_essRange`; the rest is one triangle calc.
- `mulL2_spectrum_isClosed`: rated TRIVIAL, actually TRIVIAL — reason: `rw [mulL2_spectrum]` +
  `exact essRange_isClosed`.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VI–VII — the spectrum of a
  bounded operator is a closed (indeed compact) subset of ℂ; `essRange_isClosed` is the
  measure-theoretic root of that fact for multiplication operators.
- Conway, *A Course in Functional Analysis*, 2nd ed. (1990), §VII.3 — `σ(T)` closed/compact.

## Formalization insights

- The closedness of the spectrum is often quoted as an operator fact, but for multiplication
  operators it is *prior* to the operator: it is a topological property of the essential range,
  the support of the pushforward measure `φ_*μ`. Naming it operator-free makes it reusable for
  any spectral construction built on `essRange`.

## In plain language
Picture flinging paint at a target where almost every drop lands somewhere; the "essential range" is the patch of the target the paint actually covers, ignoring a negligible scatter of stray specks. This session proves that patch is closed, meaning it has no pinhole gaps along its edge: any spot you can crowd right up against with real, non-negligible hits genuinely belongs to it. The proof works by showing the bare zone outside is wide-open territory rather than scattered dots: if a small circle around some spot catches essentially no paint, then a slightly smaller circle around every nearby spot sits entirely inside that bare circle, so bareness always spreads as a region. And because the multiplication operator's spectrum is exactly this covered patch, the operator's spectrum inherits the same no-pinhole closedness for free.
Analogy confidence: 85/100

## How this connects to the mass gap

A mass gap is a *gap in a closed spectrum*: the set `{0} ∪ [Δ, ∞)` is closed, and the gap
`(0, Δ)` is the open hole. `essRange_isClosed` guarantees the continuum operator's spectrum is
the kind of set a gap can be cut from — the topological precondition for the mass-gap shape to be
well-posed, now proved for the continuum operator.

## What should happen next

- The designated multi-session build: charter-#1 unbounded multiplication operator `M_φ` on
  `L²(μ)` (domain density → closability → self-adjointness → spectrum). Or a fresh uncovered
  benchmark / build-queue item to keep variety between sustained builds.

## Open questions

- Is `essRange φ μ` also **bounded** (hence compact) when `φ ∈ L^∞`? (Plausibly `essRange ⊆
  closed ball of radius ‖φ‖_∞`; a clean companion to `essRange_isClosed`.)

## Sorry status changes

None — both theorems are net-new genuine declarations, not sorry closures. Open count steady at 13.

## Session audit

- Build: clean (targeted replay green); both axiom-clean, `assert_no_sorry`.
- Honesty: chose the operator-free (stronger) statement; rejected the dishonest doc-snapshot
  "fix" and the un-completable charter fragment, recording both choices.
- Loop: prior cycle's `loop_publish` pushed + deployed (verified live).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean` (+2 theorems, +guards)

## Activity log highlights

essRange_isClosed + mulL2_spectrum_isClosed committed + pushed (7ef3564e8). The continuum
operator's spectral picture is now complete topologically too (spectrum = closed essential
range). ~6 live-feed events (proved×2, insight, pattern, pivot, strategy). Charter-#1 scoped as
the next multi-session build.
