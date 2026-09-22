# Session 907 — 2026-09-20 — the bridge was already built, a mile upstream

## Goal

Loop iteration 2, opened by s906's warm-start. The structured execution plan came
back with `primary: null` and no fallbacks — the second session running — while
the briefing *prose* carried a clear objective: *"advance the highest-leverage
charter brick — run `make build-queue ARGS=--priority`, or take the wall's named
referent below as the brick to build."*

Its named default pickup was `horizontalLift_unique`. I did not swing at it, and
the reason is the session's first finding.

**Outcome:** road-2026-08-26-001 **COMPLETE, 15/15** — the bounded Borel
functional calculus now exists at `BorelPVM` grade. Full build green at 8755
jobs. One proposal filed against the charter's own top build-queue priority,
which is priced for a construction that already exists.

## What we proved

### `offDiagOpB` — the bounded Borel calculus at BorelPVM grade

    offDiagOpB E f _ _ : H →L[ℂ] H     with     ⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}

plus `eq_offDiagOpB_of_inner`, the uniqueness companion that makes "the unique
bounded operator with that property" a theorem rather than a description.

`PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean` — 50 declarations,
845 lines, **one import**, pure kernel. Verified from this seat: recompiled,
zero `sorry`/`admit`/`native_decide` tokens across the directory, `#print axioms`
on the operator and all four headline theorems reads exactly the kernel three,
19 build-gated assertions.

**Why a second grade exists.** The all-sets `ProjectionValuedMeasure` demands
`proj` on *every* subset and is over-quantified: a representing all-sets PVM for
a continuous-spectrum operator would extend Lebesgue measure to all subsets
(Banach–Kuratowski 1929). `BorelPVM` asks only for measurable sets and is the
grade at which `spectral_theoremB` is *proved* rather than axiomatised.

**The finding that made the port cheap:**

> The bounded Borel calculus was never using the over-quantification it was
> stated over.

Checked, not assumed. Across the whole chain `E.proj` is evaluated in exactly
**six** places, and in every one the set arrives *together with* its measurability
witness — from `Measure.ext`'s binder, or the caller's `hS`. No band is ever
formed and then asked to be measurable afterwards. The other ~44 declarations
never mention `proj` at all: Bochner integration against positive measures plus
Hilbert-space norm algebra, to which the grade is invisible. The Riesz layer is
grade-blind by construction. Banach–Kuratowski bites on the **existence** of a
representing all-sets PVM, not on any step of this argument.

What the gap actually was: the pre-existing B-grade state-slot lemmas covered
**indicator symbols only**. General bounded measurable symbols, the norm bound,
and Hermitian symmetry (`offDiagIntegralB_conj_symm`) were all absent.

`offDiagOpB_bound_irrel` is worth singling out — the operator depends on `f`
alone, not on the bound `C` nor on the proof terms. It is proved *through*
uniqueness, and it is the kind of corollary only a uniqueness statement supplies.

## What we advanced but didn't complete

**The sharp constants.** `C` rather than `2C`, for both the form and the operator
norm, are not proved. The 2 is an artifact of the polarisation route. At all-sets
grade the sharp constant comes from a ~340-line chain (simple-function fibre sums
→ Bessel → DCT) that has not been ported — **and that chain evaluates `E` on the
fibres of a simple function, which ARE measurable as preimages of singletons, so
it ports.** Unported work, not a grade obstruction; the sharp bound holds outright
at the Dirac instance in the control file.

The building agent flagged this itself, in those words, *because "the sharp bound
is missing at B grade" reads far too easily as "the sharp bound needs all-sets
structure."* That distinction is the difference between a route limit and a
mathematical obstruction, and it is exactly the kind of thing that decays into a
false blocker if nobody writes it down.

## What worked / what didn't

**Worked: declining the briefing's default pickup, on evidence.**
`horizontalLift_unique` has 10 logged attempts whose last entry (s901) is a
POSTMORTEM reading *"WHAT ERRORS: none — there is no failing tactic to cite, and
that is the finding"* and *"NEXT SESSION SHOULD TRY FIRST: nothing on this
marker."* The reason is kernel-checked, not prose: `HorizontalLiftGap.lean:211`,
`lift_uniqueness_underdetermined`, sorry-free and gated, exhibits two lifts of one
base path that **agree at t=0, differ at t=1, and are both horizontal** — because
`pathVelocity_coords` is `Exists.choose` of a property whose entire content is
"constant paths have zero velocity", and the term the tree selects is the zero
assignment, under which every path is horizontal.

The statement is true classical mathematics (Kobayashi–Nomizu I, Prop II.3.2) and
**underdetermined by the exposed interface**. Swinging would have been the
eleventh decline or the first futile attempt.

**Worked: the one import.** The agent produced a minimal-imports variant
unprompted, and the whole 845-line chain compiles on `import …BorelPVM` alone.
That is what let the module sit directly above `BorelPVM.lean` with no
architectural argument needed.

**Didn't work, and it is mine:** I told the user the briefing had "no objective"
on the strength of `primary: null` in the execution plan, when the briefing prose
had a clear one. The structured field being null is a real defect —
`prop-2026-09-01-001` — but conflating "the JSON field is empty" with "the
briefing says nothing" overstated it, and I corrected it in the next message.

## Proof patterns discovered

**A grade distinction can be load-bearing in a statement and invisible in its
proofs.** The whole all-sets/Borel split exists because of a set-theoretic
impossibility — and not one step of the bounded calculus touches it. The way to
find that out is to count where the structure is actually *used*: six `E.proj`
evaluations across 50 declarations, each with its witness in hand.

**The conjugation side is worth a semantic control, not a convention lookup.**
The agent verified `offDiagIntegralB_conj_smul_left` by instantiating it at the
Dirac PVM with the unit symbol, where it reduces to Mathlib's `inner_smul_left` —
and refuted the flipped version by deriving `-i = i`. That is stronger than
matching the all-sets file's spelling, which is what I would have done.

## Difficulty calibration

| item | estimate | actual |
|---|---|---|
| `U3a-iv-borel-grade` | ~300 lines of port | 845 lines, two stages, first-attempt compiles |
| build-queue #1 retirement | 500–1500 lines (Riesz–Markov) | **construction already exists**; 3 carriers |

The port estimate was low by ~2.8×, and honestly so — the road note said "the
transfer is expected to be routine", and it was routine but not small: the
indicator-only starting point meant the whole sesquilinear layer had to be built,
not transported.

## Literature

- **Banach, S. & Kuratowski, C.**, *Sur une généralisation du problème de la
  mesure*, Fund. Math. 14 (1929) 127–131 — the impossibility that forces the two
  grades. Under CH there is no extension of Lebesgue measure to all subsets, so a
  representing all-sets PVM cannot exist at continuous spectrum.
- **Ulam, S.** (1930) — the real-valued-measurable-cardinal strength of the same
  question, cited in `BorelPVM.lean`'s header alongside Banach–Kuratowski.
- **Reed & Simon**, *Methods of Modern Mathematical Physics I*, Thm VII.2 — the
  characterisation `⟪x, T_f y⟫ = ∫ f dμ_{x,y}` that `offDiagOpB_inner` is.
- **Kobayashi & Nomizu**, *Foundations of Differential Geometry* I, Prop II.3.2 —
  the horizontal-lift uniqueness that is true, and underdetermined here.

## Formalization insights

**An axiom can sit at a grade the project has already condemned.** The 2026-08-06
audit P0 established that the all-sets grade is CH-unsatisfiable at continuous
spectrum and moved the Clay flagship to `SpectralMeasureB` / `HasMassGapB`.
`spectralPVM_exists_axiom` asserts all-sets existence for every bounded
self-adjoint operator and **was not moved**. It has also been found inconsistent
once before: the s239–646 form collapsed via `E(ℝ) = I` to "T = I for every
bounded self-adjoint T".

**A price can be stale by an order of magnitude in the direction that stops
work.** The registry says retiring that axiom "means building the PVM-from-CFC
construction (Riesz–Markov), 500–1500 lines estimated." `spectral_theoremB`
already runs on that construction, carries **no axioms at all**, and gives `∃!`
for *unbounded* operators. The axiom's blast radius is three declarations.

## Session audit

- **Commits:** 3 (the calculus + road landing, the proposal, this journal),
  pushed to both remotes.
- **Full build:** 8755 jobs, 0 errors — the +1 over s906's 8754 confirms the new
  module is in the build graph rather than merely compiling standalone.
- **Roads:** 15/15, 17/17, 7/7 complete; road-003 at 7/8, its one open unit
  blocked on `prop-2026-08-31-001`. Every road is now landed or waiting on a
  decision that is Mischa's.
- **Proposals:** 5 → 6 open. All six are blockers; none is work I can execute.
- **Agents:** 2, 0 errors. Every Lean claim recompiled and `#print axioms`-ed from
  this seat before being believed.

## In plain language

A works order sat at the top of the queue: *build a bridge across the river.*
The quote attached to it was large, and it had been at the top for a long time
because of that. Walking the bank, it turns out the river was bridged years ago,
a mile upstream, by a crew building something else — and the three carts still
waiting on this side could simply be sent round.

That is the shape of the session's main finding. The other half is a smaller
version of the same thing: a calculus was certified for a hazardous material it
never actually touches, so the certificate was never what made it work, and
moving it to the safe grade cost a port rather than a proof.

Analogy confidence: 86/100

*Where it breaks:* the upstream bridge carries a different kind of traffic. The
proved theorem is at the weak-operator tie over unbounded operators; the axiom is
a strong tie over bounded ones. The crossing exists — whether *these* carts can
use it is the part I have not measured, and the proposal says so.

## How this connects to the mass gap

`HasMassGap` — the Clay predicate itself — rode the all-sets grade until session
797, when the audit found it CH-unsatisfiable *at exactly the physical Yang-Mills
Hamiltonian*: a continuous-spectrum operator. That repair moved the flagship to
`HasMassGapB`. This session finished the corresponding move for the bounded
functional calculus, and found that the last all-sets axiom in the spectral
bridge never got the same treatment.

The mass gap is a statement about the spectrum of an unbounded operator. You
cannot state it soundly over a measure that cannot exist.

## What should happen next

1. **`prop-2026-09-20-001`** — the cheapest of the six open proposals to decide,
   and it unsticks the charter's #1 priority.
2. **The sharp-constant port** (~340 lines, fibre sums → Bessel → DCT) brings the
   B grade to parity. Named, scoped, unblocked.
3. **`norm_sq_polarization_add` is misfiled** — it takes no PVM argument and
   belongs to neither grade; it sits in the `ProjectionValuedMeasure` namespace by
   accident of where it was first needed.

## Sorry status changes

None. 7 open, unchanged. Both of the "attackable" ones are the horizontalLift
pair, which `lift_uniqueness_underdetermined` shows are underdetermined by the
exposed interface rather than unproved — a state the classifier has no vocabulary
for, which is `prop-2026-09-01-001`.

---

## POST-CLOSE-OUT ADDENDUM (2026-09-21) — the six-proposal research, and what to do first

Written after `make loop-end`, at Mischa's request for "the best, most informed, most
researched solutions for the 6 open proposals". Twelve agents, 2.0M tokens, 0 errors: six
deep dives, each adversarially verified. **Full results: `META/six-proposals-2026-09-21/`
— read that instead of re-running the work.**

### Do these two FIRST — they need no decision (s837 blanket L2)

1. **Three live dashboard falsehoods.** `dashboard/src/html/client-app.js:8090` publishes
   against live data: *"5 honestly flagged (1 open lithium-7 tension + 2 planted mutants
   ...)"*. 1 + 2 = 3, not 5 — verified at source. Two sibling strings share the shape
   (~:2559 story ternary, ~:2574 footer). Fix by deriving the split from
   `source_path == "PhysProof/Validation/MutationTest.lean"`, the discriminator already used
   at `build-proof-atlas.py:1280`, rather than hardcoding counts. ~20 lines, one file,
   needs `make deploy`.

2. **Extend `detect-refuted-called-debt.py` to non-Lean surfaces** (`docs/*.json` and the
   planning `.md` files) with upstream-PR / retirement-candidate vocabulary. This is the
   gap that let a live falsehood survive the s906 sweep — see below.

### What was already fixed (commit `9749b2d2c`)

`release-audit.py --what-blocks yang-mills` reported **4 blockers**; one instructed every
session to file a Mathlib PR for `weighted_stepFun_L2_convergence` — an axiom that is
KERNEL-REFUTED (s800) and was deleted in s906. The pillar criteria asked for a false
theorem to be contributed upstream, and claimed ×11 use sites for a declaration that does
not exist. Retired at both surfaces; **Yang-Mills now reports 3.**

It survived my own s906 sweep because `detect-refuted-called-debt.py` scans `.lean` files
only — 441 of them, 0 unsuppressed — and every JSON or Markdown planning surface was
outside its field of view. One of those is machine-readable and feeds the pillar audit.

### Decision order for the five that remain (by leverage, not age)

1. `prop-2026-09-20-001` — **SOUND (90%)**, a soundness repair, fully specified. Two traps
   already found: a build-breaking ident pin at `PVMBridge.lean:2503`, and
   `detect-allsets-quantification.py` — an `INTEGRITY_CHECKS` member whose self-validation
   requires the very axiom being deleted, so deleting it makes `make integrity` report
   **green on a blind check**.
2. `prop-2026-08-30-001` — **expires 2026-09-29**. Needs only a narrow answer: Mischa
   already decided the shrink question in August (`prop-2026-08-12-001`, *"in preference to
   shrinking the contract: keep the full mandate, add a real tripwire"*). The live question
   is whether that tripwire works — and it currently counts `Read` calls, which cannot
   distinguish reading from having-read.
3. `prop-2026-09-12-003` — mostly not a decision; only re-basing the public vitals series
   (8 → 7) wants a yes. Fix at the two WRITERS, not ~17 readers.
4. `prop-2026-09-19-002` — after item 1 above, a wording yes/no.
5. `prop-2026-09-01-001` — its stated blocker is VOID (s397 made LAND informational; all
   regimes exit 0). Better route: register both markers in `.refused-escapes.json` rather
   than adding a fifth evidence tag — the tag route is used by zero records and is inert on
   `_exists_unconditional` behind the prefix gate.
6. `prop-2026-08-31-001` — the only **REFUTED** research. Do not decide on this evidence.
   Zero instances exist, so any option is cheap; the verifier's option (b) (a new
   differently-named interface) avoids redefining a published name.

### The lesson this round is actually about

Four of six proposals dissolved or changed shape on contact with the tree. A proposal
freezes the reasons that were true when it was filed, and three weeks is enough for it to
become archaeology. **The queue is a list of DATED questions, and the date is
load-bearing.** Before acting on any queued item, re-measure its evidence first — the
`stale_claims` field in each research file is that measurement, already done.

