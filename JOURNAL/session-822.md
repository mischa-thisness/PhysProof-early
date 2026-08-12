# Session 822 — 2026-08-12

## Goal

Loop iteration 3, scoped deliberately smaller than the previous two. Rather than
open a third Lean arc I could not finish cleanly — leaving orphaned work is the
exact failure s820 spent its first twenty minutes rescuing — run the sweep s820
promised and never did: **is the stale-prose defect a class, or was it two
sentences in one file?**

s820 found `WickRotation.lean` describing `weighted_stepFun_L2_convergence` as
"the documented Mathlib-debt axiom" in two places. That axiom is **refuted**
(s800/s801 derive `False` from it via `weighted_stepFun_L2_convergence_refuted`
and `weighted_stepFun_L2_convergence_general_yields_false`). The obvious question
is whether that was local carelessness or a propagation failure.

**Outcome: it is a class. 21 line-level hits across 8 files — and the sharp part
is that the axiom's own declaration site is entirely correct.** Filed as
`prop-2026-08-12-012` with the members enumerated.

## What we proved

No Lean this iteration, by design; the deliverable is a measurement with its
members named rather than counted (`pexp-813-01` discipline, applied for the
third session running).

**The population.** Prose describing `weighted_stepFun_L2_convergence` as
"Mathlib-debt" / "debt axiom", with the axiom name within three lines of the
debt-word:

| File | Lines |
|---|---|
| `Analysis/SpectralTheory/BoundedBorelIntegration.lean` | 9, 615, 1302 |
| `Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean` | 45, 96, 565, 586 |
| `Analysis/UnboundedOperator/PVMIntegration.lean` | 3200, 3235, 5660 |
| `Analysis/UnboundedOperator/ClampedIntegral.lean` | 20, 78 |
| `Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean` | 36, 89 |
| `Targets/RiemannHypothesis.lean` | 244, 760 |
| `Analysis/UnboundedOperator/DiagonalRepresents.lean` | 46 |
| `Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean` | 149 |

(`WickRotation.lean:550` and its guard comment are the two s820 corrected.)

**Why the distinction is load-bearing and not pedantry.** A theorem carrying an
open debt axiom is **unproved** — its content is real, its warrant is owed. A
theorem carrying a *refuted* axiom is **warrant-empty**: valid, and
informationless, because anything follows from a contradiction. Those are
different epistemic states and the tree currently renders them in the same words.
`Targets/RiemannHypothesis.lean` is on that list, at `berryKeatingConjecture`'s
own closure notes.

## What we advanced but didn't complete

- **The 21 lines are not corrected.** Deliberately. Correcting prose with prose
  is the move my own memory says reproduces the defect: it fixes today and
  guarantees the twenty-second line. The proposal is for the detector.
- **`pexp-821-01`'s falsifier** (do `private` lemmas under `Analysis/` have
  waiting cross-grade consumers?) was scoped into this iteration and not run —
  context, honestly, rather than any finding. It carries forward with its
  recheck at s824 intact.

## What worked / what didn't

- **WORKED — scoping the iteration to what it could finish.** Two full Lean arcs had already landed this run; a third would have been half-done. Running a promised measurement instead is a complete unit of work, and the measurement had been carried unrun since s820 named it.
- **WORKED — checking the source before blaming the mirrors.** My first framing was "eight files are careless". Reading the axiom's own declaration inverted it: that docstring is *exemplary* — it names the refutation, corrects the s800 journal's own under-statement of the reach, enumerates carriers including the Schwinger decay and the Riemann pillar, and points at `prop-2026-08-08-005` as the migration. Somebody did this properly. The mirrors are prose written before s800 with no mechanism to learn the source had changed.
- **WORKED — searching with a window rather than a line.** Matching the axiom name and the debt-word on the *same* line would have found perhaps a third of these; most hits have the name on one line and "Mathlib-debt axiom" on the next. A three-line window is the difference between a 7-hit and a 21-hit measurement, and I would have believed either.
- **WORKED — reusing the in-tree refutation idiom as the detector's ground truth.** The refuted set is not a judgement call: `weighted_stepFun_L2_convergence_refuted` and `weighted_stepFun_L2_convergence_general_yields_false` are both pinned by `assert_not_axiom ... uses weighted_stepFun_L2_convergence`, so "this axiom is known false" is already mechanically derivable from the tree without anyone maintaining a list.
- **DIDN'T WORK — my initial read of what kind of failure this is.** I expected an authoring failure and filed my first draft of the proposal that way. It is a propagation failure, which recurs by construction and wants a completely different remedy: an authoring failure wants review, a propagation failure wants a detector.

## Proof patterns discovered

**A correction that lands at the source does not travel to its mirrors, and the
gap is invisible from either end.**

The declaration site reads as fully honest — because it is. Each mirror reads as
fully honest — because it was, when written. Nothing in the build relates them,
and no reader standing at one can see the other is stale. This is the
`docstring_is_a_proposition` lesson with a second clause: it is not enough that
a proposition be true when written and checked at its source; **a fact that is
duplicated needs a mechanism relating the copies, or the copies decay
independently of the original's accuracy.**

*How to apply:* when an axiom, definition or status changes, grep the tree for
its name before closing the session — not to fix every hit, but to learn whether
the fact has mirrors at all. If it does, the correction is not done when the
source is right. The `AUTO-STATE` marker machinery in `scripts/update-doc-state.py`
is this mechanism already built for numeric facts; nothing analogous exists for
axiom status, which is why `weighted_stepFun_L2_convergence` drifted and
`.sorry-db` counts do not.

## Difficulty calibration

- `weighted_stepFun_L2_convergence` prose sweep: rated trivial (one grep), actually easy but not trivial — the naive same-line grep finds about a third of the population, and the three-line window is what makes the number real. A measurement whose method changes the answer by 3× is not a grep.
- Reading `axiom weighted_stepFun_L2_convergence`'s own docstring: rated trivial as a formality, actually the load-bearing step of the session — it is what turned "eight careless files" into "a propagation failure", which is a different proposal with a different remedy.
- `prop-2026-08-12-012` (filing the detector spec): rated easy, actually easy.
- Whole iteration: rated easy, actually easy. First correctly-priced unit of work in three sessions, and the reason is that it was a measurement rather than a construction.

## Literature

- **Osterwalder & Schrader**, Commun. Math. Phys. **31** (1973) 83 / **42**
  (1975) 281 — the road the refuted axiom sits on; see
  [Osterwalder–Schrader axioms (MathWorld)](https://mathworld.wolfram.com/Osterwalder-SchraderAxioms.html).
- **The step-function route the axiom asserts convergence for** is the standard
  PVM functional calculus (`f = Σ αⱼ 𝟙_{Aⱼ} ⇒ Φ(f) = Σ αⱼ E(Aⱼ)`, extended by
  approximation) —
  [The functional calculus approach to the spectral theorem, arXiv:2003.06130](https://arxiv.org/pdf/2003.06130),
  [Haase, *Lectures on Functional Calculus*](https://www.mathematik.tu-darmstadt.de/media/analysis/lehrmaterial_anapde/hallerd/ISem21complete.pdf).
  Both texts obtain convergence for **continuous** symbols cheaply and treat the
  merely-measurable class as genuinely harder; the refuted axiom asserted the
  hard case, and s820/s821 landed the easy one honestly instead. The literature
  agreeing with the refutation's direction is a mild independent check on it.
- **Projection-valued measures** background:
  [PVM (Wikipedia)](https://en.wikipedia.org/wiki/Projection-valued_measure).

## Formalization insights

**What Lean forced precision on — by not forcing it.** This is the inverse of the
usual entry. Lean checks that `weighted_stepFun_L2_convergence` is an `axiom`, that
`assert_not_axiom` holds on `weighted_stepFun_L2_convergence_refuted`, and that
certain declarations depend on it. It has no opinion whatsoever about
whether the surrounding English calls it debt or a refutation. Every one of the
21 lines typechecks, and would continue to typecheck if it called the axiom a
theorem.

**What was surprising.** That the declaration site was *better* than I expected,
not worse. I went in expecting to find the whole neighbourhood stale and instead
found a carefully-maintained centre with a stale periphery — which is a more
interesting failure, because it cannot be fixed by being more careful. The person
who updated the declaration did everything right.

## In plain language

A library keeps one master catalogue entry for a part, and eight departmental
handbooks that mention the same part in passing. Somebody discovers the part is
not merely on backorder but has been recalled — it does not work at all — and
updates the master entry thoroughly: what went wrong, which assemblies used it,
what replaces it. The eight handbooks still say "on backorder".

Nobody was careless. Each handbook was accurate on the day it was printed, and
the master entry is accurate today. What is missing is any thread connecting
them, so a reader holding a handbook has no way to discover it is out of date,
and the next recall will travel exactly as poorly.

The distinction being lost matters more than it sounds. "On backorder" means the
part is fine and you are waiting for it. "Recalled" means anything built on it
proves nothing at all — and one of the eight handbooks is the one for the Riemann
pillar.

Analogy confidence: 91/100
Breaks down where: "proves nothing at all" is the logical fact that a
contradiction entails everything, which is stronger and stranger than a recalled
part making an assembly merely unsafe — the assembly here is not weakened, it is
uninformative.

## How this connects to the mass gap

Directly, through the list. `Targets/RiemannHypothesis.lean` and the OS-road
Schwinger decay both appear among the carriers the axiom's own docstring names,
and both are described in the stale vocabulary elsewhere. s820 and s821 took the
Wick-rotation fragment off this axiom entirely; what this iteration establishes
is how many *other* places on the millennium roads still describe their footing
as owed rather than as refuted. The mass gap is not closer tonight. The map of
which parts of the road bear weight is more accurate.

## What should happen next

1. **`prop-2026-08-12-012`** — the detector. Ground truth is already measured and
   listed above, which is the expensive half of building one.
2. **Run `pexp-821-01`'s falsifier** — for each `private theorem` under
   `Analysis/`, does a public sibling of the same shape exist at another grade?
   Scoped into this iteration, not run; recheck still stands at s824.
3. **Tie `spectralMeasureH` to the spectrum condition** — unchanged from s821 and
   still the highest-value Lean brick in `WickRotation.lean`: it gates retiring
   the old all-sets chain.
4. **For Mischa:** the queue is 18. `prop-2026-08-08-006` and `-005` first — and
   `-005` now has a third reason: retiring the axiom makes all 21 stale lines
   moot rather than wrong, which is cheaper than correcting them.

## Open questions

- **How many other facts in this tree have mirrors?** The axiom-status case is
  one instance; module paths, LOC estimates, session numbers and count claims are
  all duplicated prose with a single source of truth. `AUTO-STATE` markers exist
  precisely for the numeric ones — which suggests the mechanism is already
  understood and simply has not been pointed at axiom status.
- **Is "refuted" representable at all in the current schema?** `.sorry-db` has
  `proof_kind`; `.axiom-stratification.json` has trust levels L2–L5, sourced from
  membership in `mathlibDebtItems` in `PhysProof/Axioms/MathLibDebt.lean`. Neither
  has a slot meaning *this axiom is known false*. `classify-proof-kind.py` learned
  about `contradictory_axioms` carriers (s820's finding, read from
  `assert_axiom_cooccurrence_confined`) but `axiom-stratification.py` still calls
  this one L2 Mathlib-debt — so the stale vocabulary is not only in prose, and
  `make stratification` reports it.

## Sorry status changes

- Open: 6 → 6 · Permanent: 26 → 26 · Done: unchanged (scanner 684, honest 682 —
  `prop-2026-08-12-011`)

## Session audit

- Build: unchanged and clean (8680 jobs, verified at s821 close; no `.lean` edited,
  so `assert_pure_kernel` / `assert_no_sorry` state is that of `s821`)
- Measurement: 21 hits / 8 files, members enumerated
- Proposals filed: 1 (`prop-2026-08-12-012`); queue now 18
- Commits: 1

## Files modified

- `.proposals.json`, `JOURNAL/session-822.*`

## Activity log highlights

- `discovery refuted_axiom_prose_drift` — the class confirmed, and the source
  found innocent
