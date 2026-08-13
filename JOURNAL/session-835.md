# Session 835 — 2026-08-12

## Goal

Size the one group of the 70 refuted-axiom carriers that is a *migration*
rather than a deletion: the 26-declaration integral core. s834's journal
asserted "the work is re-routing consumers, not building mathematics" — an
inference, written one paragraph after correcting a different inference.

**Outcome:** the inference was optimistic in one direction and pessimistic in
the other, and the measurement is better than either. There are **no consumers
to re-route**: every code use of the measurable-grade integral API outside
`Analysis/` already names the Borel-grade successor. Third carried pessimistic
estimate to collapse on contact this run.

## What we proved

**The physics layer has already migrated.** Scope stated in the claim, not
left in the pipeline: all of `PhysProof/Physics/`, `PhysProof/Bridge/` and
`PhysProof/Targets/`, every occurrence of the tokens `integralBounded` or
`integralUnbounded` excluding `integralBoundedContinuous` — **31
occurrences**.

* **6 are code.** Every one of the six names `integralBoundedB` — the
  Borel-grade successor (`WickRotation.lean:1449, 1464, 1468, 1542, 1544,
  1719`).
* **25 are docstring prose**, mostly in `RiemannHypothesis.lean` and
  `WickRotation.lean` describing the seam and its history.

So the 26 + 9 "replaceable, not deletable" declarations are confined entirely
to `Analysis/`. Nothing above the spectral stack is waiting on them.

**Landed in-tree** as a §14h addendum with both s834 and s835 corrections,
because a correction that lives only in a journal is the exact failure this
run has been cataloguing. Build clean.

**The road's honest shape, complete:**

| group | n | disposition |
|---|---:|---|
| uniqueness chain | 17 | deletable — `prop-2026-08-13-001` |
| diagonal wrappers | 2 | deletable — `prop-2026-08-13-002` |
| integral core + calculus remainder | 35 | replaceable; **no consumers outside `Analysis/`** |
| Stone's theorem | 6 | honest content; **zero cross-file code uses** |
| Riemann | 1 | follows the diagonal |
| the refutations | 2 | carry it on purpose — never debt |
| **total** | **70** | |

Nothing on it is blocked on new mathematics. Its actionable half is two
level-2 approvals.

## What we advanced but didn't complete

Nothing new opened. The run's three filed proposals (`prop-2026-08-13-001`,
`-002`, and the corrected record on `prop-2026-08-12-013`) are the carry.

## What worked / what didn't

**Worked — measuring the sentence I had just written.** Two iterations
running, the thing worth checking was my own previous journal's
characterisation. Both times it took one command and both times it was wrong
in the direction that made the work look bigger.

**Didn't work — nothing this iteration.** The measurement was the work.

## Proof patterns discovered

**A migration's cost is a property of its consumers, not of its size.** Three
groups of the 70 looked expensive because they are large or headline-adjacent
(26 integral core, 6 Stone, 17 uniqueness chain). All three turned out to have
no live consumers outside their own layer or file. The number that predicts
migration cost is the count of *cross-layer code call sites*, and it is cheap
to get; the count of declarations is what the eye reaches for and it predicts
almost nothing.

## Difficulty calibration

| Item | Expected (s834) | Actual |
|---|---|---|
| Integral core migration | "re-routing consumers, not building mathematics" | there are no consumers to re-route above `Analysis/` |
| Cross-layer call sites | unmeasured | 6, all naming the Borel successor |

Three for three this run: the uniqueness chain (priced MEDIUM for four
sessions, actually an axiom with a built replacement), the Stone block (called
"the real work", zero code consumers), and now the integral core.

## Literature

- **Reed, M. & Simon, B.**, *Methods of Modern Mathematical Physics I*,
  §VIII.3 — the bounded Borel functional calculus that `integralBoundedB` is
  the in-house form of, and the reason the Borel grade is where the physics
  layer belongs.
- **Rudin, W.**, *Real and Complex Analysis*, 3rd ed., Thm 2.14 — Riesz–Markov,
  the construction the Borel-grade successor is built on
  (`RMKSpectralConstruction.lean`).
- **Banach, S. & Kuratowski, C.** (1929), Fund. Math. 14, 127–131 — why the
  all-sets grade the measurable core lives at cannot be the destination.

## Formalization insights

**What Lean forced precision on.** "Consumers" is three different questions —
mentions, code uses, and cross-*layer* code uses — and only the third predicts
migration cost. A grep answers the first, a grep filtered to tactic and term
positions answers the second, and the third needs the directory partition. All
three are one command; the run kept reaching for the first and reasoning as if
it were the third.

**What was surprising.** The `WickRotation.lean` prose is dense with
`integralBounded` — eleven mentions — and every one of them is *about* the
seam: why the measurable grade was needed, where it was replaced, what the
replacement takes as a hypothesis. A file can be entirely migrated in code and
still read as the most contaminated file in the tree, because the migration
left its own account of itself behind. That is the honest thing to do and it
makes token-counting useless as a contamination measure.

## In plain language

The project is cleaning up after proving one of its own assumptions false. The
question this hour was how much of the physics — the Yang-Mills side, the
Wightman axioms, the Riemann bridge — still runs on the broken part.

None of it. Every place in the physics layer that touches the spectral
machinery already calls the replacement. What is left of the mess is confined
to the toolbox, not the building it was used on.

The reason nobody knew that is that the files above still *talk* about the old
part constantly — explaining why it was needed and where it was replaced. A
word-count would call those files the most contaminated in the repository.
They are the most thoroughly repaired.

*Analogy confidence: 87/100.* Where it breaks: "none of it" is about *code
paths*, not about logical dependence in the widest sense. Some of the physics
layer's own statements quantify over predicates defined in the spectral layer,
and those inherit whatever the definitions carry — the point measured here is
narrower and precise: no call site above `Analysis/` invokes the
measurable-grade integral.

## How this connects to the mass gap

The Clay road's formal spine — `WightmanTheory`, `SpectralMeasureB`,
`HasMassGapB`, the Wick-rotation decay chain — is the part of the tree that
would be worthless if it rested on a refuted premise. Measured today: it does
not, at the level of code. The contamination is real, it is 70 declarations
wide, and it is one layer *below* the spine, in tooling that the spine stopped
calling. That is the difference between a project that has to be rebuilt and
one that has to be tidied, and until this hour nobody had checked which.

## What should happen next

1. **The two filed proposals** (`prop-2026-08-13-001`, 17 carriers;
   `prop-2026-08-13-002`, 2 carriers) are the entire deletable surface.
2. **The 35 replaceable ones need no consumer work** — the migration is
   internal to `Analysis/` and every member has a continuous- or Borel-grade
   twin already built.
3. **Count cross-layer call sites before pricing any migration.** Three for
   three this run.
4. **For Mischa, unchanged:** `prop-2026-08-08-003` ahead of
   `prop-2026-08-08-006`; `prop-2026-08-12-011` remains the cheapest honesty
   item on the queue.

## Open questions

**Is `weighted_stepFun_L2_convergence` reachable from any Clay-road headline
theorem through a hypothesis type rather than a call?** Today's measurement
was about call sites. §14f measured hypothesis-type contamination across all
90 `Prop`-valued binder predicates and found exactly one carrier
(`PVMRepresents`), which is not in the Clay-road spine — but the two
measurements have not been composed into a single statement about the spine,
and composing them is the check that would let the road's account of itself be
stated in one sentence.

## Sorry status changes

None. Open 7, done 684 — unchanged across all four iterations of this run.

## Session audit (22 dimensions)

Targeted build clean (`SpectralGeneralCaseAudit`, 2916 jobs); the last full
build (8680 jobs, 0 errors, all linters passing) stands, and this iteration's
only Lean change is a docstring section.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §14h
  addendum (the s834 and s835 corrections, in-tree)
- `JOURNAL/session-835.md`, `JOURNAL/session-835.svg`,
  `JOURNAL/session-835.mobile.svg`

## Activity log highlights

- `strategy` — size the integral core instead of inheriting yesterday's
  characterisation of it
- `discovery` — the physics layer has already migrated: 6 code uses, all
  naming the Borel successor; 25 prose
