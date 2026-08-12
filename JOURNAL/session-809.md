# Session 809 — 2026-08-11

## Goal

The briefing's narrative named five things to build on. The first was
"reconcile s808 against the tree before anything else builds on it" — s808's
strongest claims existed only in heartbeat 535, and the retro log carried a
parse failure at `SpectralTheorem.lean:1020`. The fourth was `PVMRepresentsC`'s
pinning question, deferred in four consecutive journals (s804–s807) with an
It-from-Bit headline as its sole consumer.

**Outcome:** s808 reconciled (3 closures independently re-measured, parse error
shown stale, journal reconstructed). The pinning question **answered** — 9 new
declarations in `SpectralGeneralCaseAudit.lean` §14, all pure kernel. A tenth
was written, built, measured and then removed when the carrier gate caught it
(§ What worked / what didn't). The
overdue process metric run, and its first pass caught its own instrument. 0
sorrys closed; none were targeted — the ranked pool is five FATIGUED charter
walls and the session objective explicitly directed away from re-swinging them.

## What we proved

**`PVMRepresentsC` does not pin its PVM — and it fails differently from its
sibling.** (`PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean`
§14, 222 lines.)

The mechanism, found by reading down rather than guessing: `stepApprox`
(`SpectralMeasure.lean:419`) evaluates `E.proj` at exactly the half-open dyadic
cells `[m/2ⁿ, (m+1)/2ⁿ)` and nowhere else. Everything above it is a function of
that data — `integralBoundedContinuous` is the strong limit of `stepApprox`,
`clampIntegral` is that at the clamp symbols, `clampDomain` is where those stay
norm-bounded, `clampedIntegralUnbounded` takes their `limUnder`. So the whole
clamp calculus, hence `PVMRepresentsC`, factors through a **countable** family
of the continuum-many values of `E.proj`.

| Theorem | Content |
|---|---|
| `dyadicCell` / `AgreeOnDyadicCells` | the sampled family; "dyadic twins" |
| `dyadicCells_countable` | the quantitative form — countably many probes |
| `stepApprox_congr_pvm` | base case; a `Finset.sum_congr` |
| `integralBoundedContinuous_congr_pvm` | limits are unique |
| `clampIntegral_congr_pvm`, `clampDomain_congr_pvm` | the chain up |
| `clampedIntegralUnbounded_{domain,apply}_congr_pvm` | twins define the *same* operator |
| `pvmRepresentsC_congr_pvm` | representation transfers to any twin |
| `pvmRepresentsC_blind_off_dyadicCells` | **the headline iff** |
| `pvmRepresentsC_not_unique_of_dyadic_twin` | the reduction |

Closures measured in the shipped environment, not inferred: all nine are
`[propext, Classical.choice, Quot.sound]`.

**s808 reconciled.** Independently re-measured:
`domain_secondMoment_characterisation_yields_false`,
`diagOpMax_isSelfAdjoint_direct` and `diagOpMax_isSelfAdjoint` are all pure
kernel. The `SpectralTheorem.lean:1020` parse error in `.retrospective.json` is
**stale** — a missing `import PhysProof.Util.AssertPureKernel` during the edit,
fixed at line 179; three full builds green since. Heartbeat 535 beats the
journal on every point of conflict.

## What we advanced but didn't complete

- **The residual question is now sharp and unclosed: does a dyadic twin
  exist?** No two representing PVMs are exhibited. What is proved is that
  producing one is *exactly* that problem. Three honest remainders are named in
  the §14 header, and the middle one is the load-bearing gap: at the live
  atomic consumers (`diagPVM`, Berry–Keating, band gap), pinning is *expected*
  to hold, and that proof is **not landed**. Until it is, nothing in this
  repository says the diagonal witnesses' PVMs are unique. Naming that
  explicitly is the point — the tempting move was to assert it.
- **The historical-dependency sweep (heartbeat 535's closing question) was not
  run.** It was on this session's list and I did not get to it. Saying so
  rather than letting it slide is the whole of the s806 lesson that then slid.
- **`pexp-807-01`** is not due until ~s811; not run, correctly.

## What worked / what didn't

**Worked — coordinate before editing, in one call.** `ListAgents` showed a live
peer session, busy, whose commit was 9 minutes old. Asking it directly cost one
message and returned: loop already ended, tree is yours, and the parse error is
mine and stale. The s804 hazard (two drivers, one worktree) was avoided by a
question rather than by mtime forensics. Four further exchanges over the session
prevented a commit collision and surfaced material for the s808 journal that
existed in neither the commit body nor the heartbeat.

**Worked — read down to the definition instead of testing the predicate.** The
tempting attack was to hunt for two PVMs representing one operator. That is a
set-theory problem and would have burned the session. Reading `PVMRepresentsC`
→ `clampedIntegralUnbounded` → `clampDomain` → `clampIntegral` →
`integralBoundedContinuous` → `stepApprox` took ten minutes and made the answer
a `Finset.sum_congr`.

**Worked — the tendsto characterisation as the join.** Both integrals are
defined through `continuousLinearMapOfBilin (sesquilinearFormOfBounded …)`,
which is awkward to reason about directly. Both also have a
`…_tendsto_stepApprox` lemma, and limits are unique. Going through the
characterisation rather than the definition turned each step into three lines.

**Didn't work — the first sweep for the process metric.** It missed its own
motivating instance. Detail below; it is the session's most transferable
mistake.

**Didn't work, and this is the session's sharpest correction — the carrier gate
caught me, and the right response was to delete the theorem rather than declare
it.** I wrote `integralBounded_congr_pvm`: the *measurable* integral is built
from the same `stepApprox`, so it is grid-blind too, which kills the natural
objection that the finding is an artifact of the axiom-free clamp detour. It
compiled, and I measured its closure honestly — it carries
`weighted_stepFun_L2_convergence`. Then the **full** build failed:
`assert_axiom_carriers_confined` (`PhysProof.lean:533`) reported one new
declaration among 774,569 resting on that axiom without being listed.

The axiom is *refuted* (s800/s801) — as retained it entails `False`. So the
theorem was derivable from `False` in that neighbourhood and established
nothing its own proof did not, while growing the declared reach of a known-false
premise. s804 declared two such carriers deliberately and was right to: a
refutation must speak about the object the axiom is about, and it shipped an
axiom-free core alongside. Mine was avoidable — the headline rides the clamp
route and is pure kernel — so **the carrier was not earned**. Removed; the
claim now lives as prose in §14 with the reason it is prose, and the content it
was reaching for is already carried axiom-free by `stepApprox_congr_pvm`, which
is the mechanism both routes are literally built from. Full build green after
removal, 8680 jobs.

Third time this gate has caught its own author. The new part is that the right
resolution was *deletion*, not declaration.

**Didn't work — one more dead end worth recording.** The first idea for a cheap
non-uniqueness witness was the all-zero PVM, on the strength of `HasMassGap`'s
docstring saying a conjunct "rules out the trivial all-zero PVM". The structure
carries `proj_univ : proj univ = OrthogonalProjection.id`, so the all-zero PVM
is not an inhabitant at all on a nontrivial space. The docstring's phrasing is
loose but its intent (non-vacuity) is right; the conjunct genuinely rules out
`proj (Ici Δ) = 0`, which a legal PVM *can* satisfy. No change made.

## Proof patterns discovered

**Counting degeneracy vocabulary is not counting degeneracy routes.** Three of
five sweep candidates named ONE route in several words — in `LatticeLimit.lean`,
"gameable", "constant witness" and "statement-level vacuity" are the same
escape — and one matched on the theorem's own content ("empty spectrum strictly
between 0 and Δ"). A synonym cluster reads as a multi-route docstring to any
regex that counts markers. Cluster per docstring before counting.

**A new detector's first run measures the detector — and the cheapest way to
know is to bury a coin you already found.** v1 of the sweep scored 11,503
docstrings and missed `self_verification_chain`, the instance the hypothesis was
built from. Cause: its vocabulary came from the *abstract statement* of the
hypothesis ("constant-witness", "echo route", "the fix") rather than from the
words the instance uses ("constant-output", "input-echoing", "the intended
composite proof"). v2 asserts the control and exits nonzero without it. Third
confirmation of this in the current arc; the new part is that writing the
detector from the *description* rather than the *instance* is the specific
mechanism.

**Two predicates over the same object can fail for structurally different
reasons, and the repair for one is not available for the other.** `RepresentsB`
(s774) was blind to a *symmetry*: both clauses factor through `λ²`, so the
mirror PVM at −1 represented the identity, and `RepresentsBW` repaired it by
adding a clause that sees the sign. `PVMRepresentsC` is blind by *resolution*,
and no added clause raises resolution — the grid is in the definition of the
integral, not in the predicate. Before reaching for a known repair, check which
kind of blindness you have.

## Difficulty calibration

`PVMRepresentsC` pinning was carried for four sessions as an open question with
no difficulty rating, which is itself the finding: the reason it kept sliding
was that nobody had priced it. Priced honestly: the *blindness* half is EASY
(~2 hours, 222 lines, one insight — read down to `stepApprox`). The *existence
of a twin* half is genuinely hard and set-theoretic. Bundling them under one
unrated question is what made it look like a wall. This is the same
multi-route-under-one-plan shape `pexp-803-02` measures, applied to a question
rather than a docstring.

No `.sorry-db` target was attempted, so no per-target calibration applies.

## Literature

- M. Reed & B. Simon, *Methods of Modern Mathematical Physics I*, Thm VIII.6 —
  uniqueness of the spectral resolution. The theorem §14 shows the clamp-grade
  predicate is *not* strong enough to state, and which the Borel-grade
  `spectral_theoremB` (s781) carries instead.
- S. Banach & C. Kuratowski, *Sur une généralisation du problème de la mesure*,
  Fund. Math. 14 (1929) — why the all-sets grade is CH-uninstantiable at
  continuous spectrum, hence why the residual twin question is moot there.
- S. Ulam, *Zur Masstheorie in der allgemeinen Mengenlehre*, Fund. Math. 16
  (1930) — the real-valued-measurable-cardinal strength of a total extension;
  the shape a twin at continuous spectrum would have to take.
- P. Halmos, *Introduction to Hilbert Space and the Theory of Spectral
  Multiplicity* (1951), §§36–39 — the classical treatment of when spectral
  measures on generated σ-algebras determine each other, which is the
  atomic-case argument §14 names as the next brick and does not prove.

## Formalization insights

**What Lean forced precision on.** "Does the predicate pin its PVM?" is not one
question. Lean splits it cleanly into (a) what the predicate can *see* — a
congruence statement, decidable by reading definitions — and (b) whether what it
cannot see is ever *different* — an existence statement about all-sets PVMs.
Prose runs the two together, which is exactly why it survived four sessions:
each session correctly judged the second half too expensive and inherited the
first half's cost from it.

**What was surprising.** That the countable grid is in `stepApprox`, i.e. in the
*measure-theoretic engine*, not in any of the four predicates layered above it.
Every representation predicate in the family inherits it. The s797 note calling
the all-sets grade "legacy" and the Borel grade its successor reads differently
now: the calculus was always Borel-generated, and the *type* was the thing out
of step.

**A shape worth naming.** `ProjectionValuedMeasure` has 2^𝔠 degrees of freedom
and every integral built on it constrains countably many. A type and its
calculus disagreeing about grade is not a bug in either — it is a gap that
lets independence results in (s805) and lets predicates go blind (today).

## In plain language

A spectral measure is the instruction book that tells you how a quantum
observable divides the world up: for any set of possible readings, it hands
back the projection that answers "did the measurement land in there?" The
question this session settled was whether the operator determines its own
instruction book.

It does not, in the way the test we use actually reads it. The test weighs the
instruction book on a fixed ruler with countably many notches — dyadic
intervals — and never consults it anywhere else. Two instruction books that
agree at every notch are, to this test, the same book, however differently they
answer between the notches. That is now a theorem, not a suspicion.

What is *not* settled is whether two such books exist. Between the notches
there is only the wild territory of non-measurable sets, and whether anything
genuinely different lives there is a question about set theory, not about
quantum mechanics. For the concrete cases this library actually uses — where
the observable has a discrete ladder of levels — the expected answer is that
the book is unique. That proof has not been written, and until it is, nothing
here claims it.

Analogy confidence: 84/100
Breaks down where: "notches on a ruler" suggests the grid is a choice of
instrument that a finer instrument could improve. It is not — the grid sits in
the definition of the integral, so there is no finer reading available without
rebuilding the calculus. The metaphor also makes the two books sound like
concrete rival objects; whether either differs from the other is precisely the
part nobody can exhibit.

## How this connects to the mass gap

The Clay-road predicate rides the spectral layer, and the honest content of
`HasMassGap` depends on `SpectralMeasure`'s `represents` field meaning what it
appears to mean. The s771 repair made that field tie the PVM to the operator
(§11: a certified PVM pins its *operators*). §14 completes the picture in the
other direction and finds it weaker than the name suggests: the tie does not
pin the *measure* beyond a countable grid.

This does not weaken any landed mass-gap result — `WightmanTheory` and the
flagship predicate have ridden the Borel-grade `HasMassGapB` since s797, and
`spectral_theoremB` (s781) carries genuine existence *and* uniqueness there. It
sharpens the reason that migration was right, and prices the residue on the
legacy grade that the diagonal, Stone and condensed-matter witnesses still use.

## What should happen next

1. **The atomic pinning theorem** — the named next brick. For an atomic PVM,
   singleton values are reachable from the dyadic cells by continuity from
   above, and `proj_inter` then forces agreement on every set. That closes the
   residual question for every live consumer of `PVMRepresentsC` and is the
   difference between "we know what the predicate cannot see" and "we know the
   diagonal witnesses are unique". Estimated 150–250 LOC.
2. **Test the peer's synthesis, do not cite it.** A peer session proposed that
   the all-sets quantification (s805), the integer-grid domain collapse (s806)
   and today's countable-grid blindness are one defect in three costumes, with
   `prop-2026-08-08-005` as the shared repair. I checked the one direction I
   could — the measurable integral is grid-blind too, so it is not a clamp-route
   artifact — and that held. The synthesis itself is unproved and nothing in the
   tree asserts it. See § Open questions for the falsifier.
3. **Run the historical-dependency sweep.** Carried from s808, not run today.
4. **For Mischa:** `prop-2026-08-08-006` then `-005` (now the shared-repair
   candidate for three findings, which raises its value), then `-003`, `-001`,
   `-002`, `prop-2026-08-12-004`, `-005`, and the Cloudflare Workers token. The
   queue is 11.

## Open questions

- **Does a dyadic twin exist?** For atomic PVMs the expected answer is no
  (item 1 above). For continuous spectrum the all-sets grade is
  CH-uninstantiable anyway. The interesting case is whether there is a middle:
  a PVM that exists, is not atomic, and admits a twin.
- **Falsifier for the synthesis.** If the three findings are one defect, then
  migrating the layer to the Borel grade should close all three *without
  separate arguments*. If closing the countable-grid blindness at Borel grade
  still leaves the all-sets independence result standing on its own footing,
  they are not one defect and the shared-repair framing overstates
  `prop-2026-08-08-005`'s reach.
- **Is the `driverless_session` detector's false positive worth fixing?** It
  fired on s808 — a session with unmistakable first-person mathematical
  reasoning — because it keys on briefing-ingestion signals rather than
  cognition. The alternative reading is that the *lifecycle* is at fault for
  letting substantive work run outside a session. I did not decide this.

## Sorry status changes

None. Open 7 → 7, done unchanged. Every landing this session is a new theorem;
no `sorry` was opened or closed. The five ranked targets are all FATIGUED
charter walls and the session objective directed against re-swinging them
without their named referents landing first.

## Session audit

- Build: clean throughout. Targeted builds of
  `PhysProof.Analysis.UnboundedOperator.SpectralGeneralCaseAudit` green (2916
  jobs) after each of the two commits.
- `#print axioms` run in the shipped environment on 6 declarations (3 to verify
  s808, 3 to certify §14). All results reported above are measurements.
- `assert_no_sorry` on all 9 new declarations; `assert_pure_kernel` on the
  three headline ones. Both are build-gated, so the closures are pinned rather
  than merely reported.
- §14 is self-guarding: a change making the clamp calculus sample off-grid
  stops `stepApprox_congr_pvm` typechecking.
- Two style warnings introduced and fixed (`show` → `change`).
- `pexp-803-02` recorded, 1.0 → 2.0. **Correction to the briefing narrative:**
  it named three overdue metrics; only one was. `pexp-804-01` was measured in
  s804 and `pexp-807-01` is not due until s811.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean`
  — commits `6a8dcf748`, `2daccd448`, plus the carrier-gate removal
- `JOURNAL/session-808.md` — reconstructed from stub
- `JOURNAL/session-809.md`, `JOURNAL/session-809.svg` (+ mobile twin)
- `.process-experiments.jsonl` — `pexp-803-02` measured

## Activity log highlights

`discovery` on the s808 reconciliation (three closures, parse error stale);
`counterexample` and `discovery` on the `PVMRepresentsC` finding and on how it
differs from the s774 sibling; `milestone` on §14 landing; `discovery` +
`pattern` on the sweep instrument and the vocabulary-vs-routes lesson;
`discovery` on the layer-wide strengthening. Peer-session coordination happened
over five `SendMessage` exchanges and is not in the feed — worth noting, since
it is the reason this session did not collide with a live one.
