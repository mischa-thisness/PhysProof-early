# Session 830 — 2026-08-12 (the whole grade lived in one lemma name per proof)

## Goal

Execute `prop-2026-08-12-015` on `AntiunitaryFunctionalCalculus.lean`, the
module the s829 sweep ranked most contaminated in the tree: 5 of 8 declarations
carrying the REFUTED `weighted_stepFun_L2_convergence`. The plan as filed was
delete-two-then-build-three. The build refused the first half within two
minutes, which reordered the work and produced the session's first finding.

**Outcome:** 5 theorems proved, all pure-kernel, all first try; 1 error in my
own proposal found and corrected; the module's stale refuted-vs-debt prose
repaired; 1 reusable failure shape named.

## What we proved

All five in `PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean`,
all guarded by `assert_pure_kernel`:

- **`conjCLM_integralBoundedContinuous`** — `Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ)` for
  continuous bounded `f`. The s716 original with
  `integralBounded_tendsto_stepApprox_meas` replaced by
  `integralBoundedContinuous_tendsto_stepApprox`, and nothing else changed.
- **`conjCLM_integralBoundedContinuous_of_fixed`** — on a conjugation-fixed
  PVM, conjugating the calculus only conjugates the integrand.
- **`commutes_integralBoundedContinuous_of_fixed`** — the Streater–Wightman
  commutation step: `Θ` commutes with `∫ f dE` for every real-valued
  *continuous* bounded `f`. This is the operator-level content of Jost's CPT
  theorem in this formalization.
- **`integralBoundedContinuous_congr_proj`** and
  **`integralBoundedContinuous_congr_fun`** — the two congruences the CPT
  proofs consume, stated at the continuous grade. Written locally rather than
  imported: the tree's existing continuous congruences live in
  `SpectralGeneralCaseAudit.lean` and `StonesTheorem.lean`, both *downstream*
  of this module, and one has a different hypothesis shape (`AgreeOnDyadicCells`
  rather than projection equality).

Plus three `assert_pure_kernel` guards on `stepApprox_congr_proj`,
`stepApprox_congr_fun` and `stepApprox_conj` — the helpers whose
grade-independence is *why* all five proofs are retypes. The reason is now a
build invariant, not a remark.

## What we advanced but didn't complete

- **`prop-2026-08-12-015` steps 2–3 — the deletion of the five originals.** Now
  pure bookkeeping: the replacements exist and are pinned. What remains is
  removing the five, updating the five names in the two-sided
  `assert_axiom_carriers_confined` gate, and repairing two downstream prose
  lines (`DiagonalFunctionalCalculus.lean:17`, `DiagonalCPTInstance.lean:41`).
  Deliberately not taken in the same commit as the build: a deletion whose
  replacement landed minutes earlier deserves one full build of separation.

## What worked / what didn't

**Didn't work, and it was mine: "zero consumers".** I filed `prop-015` saying
all eight declarations of the module have zero consumers. They have zero
*cross-file* consumers. The s829 sweep ran
`grep <name> | grep -v <own-file>` — correct for *does anything elsewhere use
this* — and I wrote the answer as a total. The two congruence lemmas are
consumed three times inside the module, at lines 221, 240 and 250, by exactly
the three CPT theorems that are the other three carriers. `lake build` said so in two minutes; I reverted, corrected the proposal with the line-level evidence,
and the deletion order is now forced rather than optional.

This is the s828 error with the roles reversed. There I refused an approved
list because measurement contradicted it. Here I trusted my own measurement
past the question that measurement answered.

**Worked: probe before pricing, eighth consecutive time.** I priced the three
CPT twins at ~200 LOC of construction. Reading one proof first showed why that
was wrong: the s716 arguments never touch the measurable calculus. Each is
limit-uniqueness over a `stepApprox` sequence, `stepApprox` is
grade-independent, and its congruence helpers (`stepApprox_congr_proj`,
`stepApprox_congr_fun`, `stepApprox_conj`) are already pure kernel. The
entire "measurable-grade character" of the module was **one lemma name inside
each proof**. Five retypes, none longer than its original, all compiling first
try.

**Worked: correcting the prose in the module that most needed it.** The header
honesty note and the `@dashboard` summary both called
`weighted_stepFun_L2_convergence` a "Mathlib-debt axiom". It is refuted. Both
now say so and name the s800/s801 refutation. This is the `prop-2026-08-12-012`
class, repaired where the fraction sweep said the contamination was densest.

**Considered and rejected: importing the existing continuous congruences.**
`integralBoundedContinuous_congr_pvm` and `_congr_symbol` exist and are now
both public, which is what `prop-015` leaned on. They are downstream of this
module, so using them would mean an import inversion. Proving the two locally
costs eleven lines each and no graph surgery. Recording it because the proposal
asserted "the replacements already exist" as if that settled the matter, and
existence is not reachability — the third distinct way that sentence has been
wrong this run.

## Proof patterns discovered

- **A grade migration is a retype exactly when the proof never names the
  graded object.** Test it by reading the proof body for a lemma *about* the
  thing in the statement. In the s716 CPT proofs the only such lemma is the
  `tendsto`, and swapping it is the whole migration. Same finding as s828's
  spectral uniqueness foot; two independent sites now.
- **A scope written into a grep and dropped from the sentence.** Any `-v`,
  `--exclude` or filter flag in the command that produced a number is a scope
  qualifier, and it belongs in the **first clause** of the sentence reporting
  it, not in a methods note. The qualifier lives in the pipeline; the claim
  outlives the pipeline.
- **Existence is not reachability.** "The replacement already exists" is
  incomplete until you have checked *which side of the import graph* it exists
  on, and whether its hypothesis shape matches. Three sightings this run: a
  `private` keyword (s829), an import inversion (s830), a different hypothesis
  (s830).

## Difficulty calibration

- `conjCLM_integralBoundedContinuous`: rated MEDIUM-HARD (~200 LOC of
  construction), actually TRIVIAL — one lemma name swapped, first try.
- `commutes_integralBoundedContinuous_of_fixed`: rated MEDIUM-HARD, actually
  TRIVIAL — same swap plus the two local congruences.
- `integralBoundedContinuous_congr_proj`: rated EASY (import the existing one),
  actually EASY but for a different reason — the existing one is downstream and
  has a different hypothesis, so it was eleven lines locally.
- `integralBounded_congr_proj`: rated EASY-to-delete, actually BLOCKED — three
  in-file consumers my own sweep excluded by construction.
- `integralBounded_congr_fun`: rated EASY-to-delete, actually BLOCKED — same.

## Literature

**Jost's CPT theorem.** Jost (1957), *Eine Bemerkung zum CPT-Theorem*, Helv.
Phys. Acta 30, 409–416; presented as Thm 4-4 in Streater & Wightman, *PCT, Spin
and Statistics, and All That*. The textbook statement is about Wightman
functions at Jost points; what is formalized here is its operator-algebraic
shadow — an antiunitary involution Θ that fixes every spectral projection also
commutes with every real bounded function of the observable. Streater &
Wightman use the real-**indicator** instance, and that is precisely the instance
the continuous grade does *not* cover, which is why the twins are named a
fragment rather than a replacement.

**What formalization revealed.** A textbook says "bounded Borel function" and
means one thing. Lean has at least three: `integralBoundedContinuous`, `integralBounded`, and
`BorelPVM.integralBoundedB`, and they are built by different
constructions with different axiom closures. Thm 4-4's indicator lives in the
one that is currently refuted. No prose version of this proof could notice
that, because prose has no way to say which construction of the integral it
meant.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **"Bounded Borel function" is not one class.** The measurable-grade calculus
  and the continuous-grade calculus prove the same theorems and have different
  axiom closures. The CPT commutation result is *true* at both grades and
  *warranted* at only one.
- **Consumers are relative to a question.** `grep -v <own-file>` answers
  "cross-file consumers". Nothing in the number itself records which question
  was asked, so the number outlives its scope. This is a fact about how
  measurements are written down, not about Lean, and it cost a revert.
- **Reachability is a property of the import graph, not the environment.** Two
  perfectly good continuous congruences existed and neither was usable here.
  `#print axioms` will happily report a downstream lemma pure while nothing
  upstream can call it.

**(b) What was surprising.**

That the *entire* difference between a warrant-empty module and a pure-kernel
one was one identifier per proof. Not a different argument, not extra
hypotheses, not a lost lemma — `integralBounded_tendsto_stepApprox_meas`
becomes `integralBoundedContinuous_tendsto_stepApprox` and everything else is
character-for-character the same. The s716 author wrote proofs that were
already grade-agnostic and then instantiated them once, at the grade that later
turned out to rest on a refutation. Eight arcs of over-pricing now share this
shape: the expensive-looking thing was expensive to *read*, not to *do*.

## In plain language

CPT symmetry says that a film of any physical process, run backwards, mirrored
left-to-right, and with every particle swapped for its antiparticle, still
shows something the laws allow. Written formally, that symmetry is a mirror you
apply to the whole system, and today's theorems ask whether the mirror disturbs
any measurement of a particle's energy. It does not — but the existing proof of
that rested on a statement later shown to be false, which means it established
nothing at all.

The repair was smaller than it looked. The old proof and the new one are the
same argument; they differ in which of two constructions of "integrate a
function against a measurement" they call — `integralBounded` or
`integralBoundedContinuous`, and only one of those constructions
was built on the bad statement. So the floorboards under the part of the room
people walk on are new. The far corner — measurements that switch on and off
sharply rather than varying smoothly, which is the case the textbook theorem
actually uses — is still on the old boards, and this journal says so rather
than letting the new floor imply otherwise.

Analogy confidence: 79/100

Breaks down where: rotten floorboards still hold weight for a while, whereas a
theorem resting on a refuted axiom holds nothing at any moment — it was never
load-bearing, it only looked like it.

## How this connects to the mass gap

Through CPT, which is one of the Wightman axioms' consequences and a load-bearing
step in the project's mass-gap chain: `cpt_preserves_mass_gap` needs the
spectral-window commutation this module supplies. That chain currently routes
through the measurable grade, so — as of this session's measurement — the CPT
leg of the Yang-Mills road asserts its commutation step without establishing
it. The twins do not fix that: the window indicator is not continuous. What
they do is put the fragment that *can* transfer onto solid ground, and make the
remaining gap a named, narrow one — the indicator instance — rather than a
whole module of unclear status.

The It-from-Bit reading is the same as yesterday's and is becoming the run's
theme: what changed here is not physics but a fact about proof terms. Two
constructions of the same integral, distinguishable only by which programs the
kernel runs to accept them, and the difference between them is the difference
between a theorem and nothing at all.

## What should happen next

1. **`prop-2026-08-12-015` steps 2–3** — delete the five measurable-grade
   originals, remove their names from the two-sided carrier gate, repair the
   two downstream prose lines. Pure bookkeeping now; carrier count 75 → 70.
   EASY, one commit.
2. **`scalarMeasure_agree_Ico_of_represents` at clamp grade** — unchanged from
   s828/s829 and still the gate on `prop-2026-08-12-009`. Today's finding
   raises the prior that it too is closer to a retype than to a construction:
   read the proof for a lemma *about* `integralUnbounded` before pricing it.
   MEDIUM, ~120 lines, and possibly much less.
3. **`prop-2026-08-12-014`** — land `#closure_split` as a real instrument,
   string-addressed and fraction-ranked.

### Previous predictions

- s829 predicted `prop-015` step 1 as "EASY, ~20 lines of deletion, no risk now
  that both twins are public" — **wrong twice**: the twins were unreachable
  (downstream), and the deletion was blocked by in-file consumers.
- s829 predicted the three CPT twins at ~200 LOC — **wrong by an order of
  magnitude**, in the now-familiar direction.

### Predictions for next session

- `prop-015` steps 2–3: EASY, ~40 lines net, the only risk is a prose line I
  have not found.
- `scalarMeasure_agree_Ico_of_represents` at clamp grade: MEDIUM, but read
  first — the base rate for "this is a retype" is now 2 for 2 this run.

## Open questions

- **Does the indicator instance transfer at Borel grade?** The twins stop at
  continuous symbols, and Thm 4-4 wants an indicator. `BoundedBorelIntegration`
  covers the continuous class; s820 got the *sharp* Laplace kernel across by
  clamping, which is a smoothing trick that has no analogue for a window
  indicator. Is there a third route — approximate the indicator by continuous
  symbols and pass the commutation to the limit through
  `integralBoundedContinuous_tendsto_stepApprox` — and if so, does the limit
  survive without the very convergence lemma that was refuted?

---

## Sorry status changes

No sorry status changes. Five new theorems, none of them previously tracked as
sorrys.

Scanner: 7 open, 684 done (+0 this session)

## Session audit (22 dimensions)

```
**16/22 PASS** | 6 warnings | 0 critical | 0 skipped
WARNING rows unchanged from s828/s829. Full build clean: 8680 jobs, 0 errors,
10429 declarations (up 5), all six build-gated linters pass.
```

Manual observation: eight new `assert_pure_kernel` guards landed in a module
that previously had none, and the module's `@dashboard` `integrity: 100` field
was — and remains — 100 while five of its eight declarations were
warrant-empty. That field is hand-maintained and measures something other than
axiom closure; worth knowing before trusting it.

## Files modified

```
 PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean | ~140 +
 .proposals.json  (prop-2026-08-12-015 corrected in place)
```

## Activity log highlights

- `counterexample prop-2026-08-12-015` — my own proposal's "zero consumers" was
  zero *cross-file* consumers; build caught it in two minutes.
- `pattern scope_written_into_a_grep` — a filter flag is a scope qualifier and
  belongs in the sentence, not the pipeline.
- `proved conjCLM_integralBoundedContinuous` — plus four siblings, all pure
  kernel, all first try.
- `discovery AntiunitaryFunctionalCalculus` — eighth consecutive arc re-priced
  downward; the whole grade lived in one lemma name per proof.
- `explain AntiunitaryFunctionalCalculus` — what CPT symmetry means and what
  the repair did and did not cover.
