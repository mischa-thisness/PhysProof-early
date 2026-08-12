# Session 810 — 2026-08-12

## Goal

Take the brick s809 §14 named. That section proved `PVMRepresentsC` cannot see
its PVM off a countable dyadic grid, and reduced pinning to a single question —
*is there a dyadic twin?* — while explicitly declining to answer it. The named
next step was the atomic case, on the grounds that every live consumer
(`diagPVM` and its Berry–Keating and band-gap descendants) is atomic.

**Outcome:** answered, with a stated boundary. Three commits of mathematics —
PVM continuity from below and above, singleton agreement, atomic pinning — all
pure kernel. The session also opened **red** with a build break that was my own
from s809, and fixing it correctly meant deleting a theorem rather than
declaring it.

## What we proved

**1. PVM continuity along monotone and antitone families**
(`SpectralMeasure.lean`, commit `9f40442c0`).

The structure gives σ-additivity on *disjoint* families. The two everyday
consequences were absent and are not derivable by rewriting:

- `tendsto_proj_iUnion_of_monotone` — continuity from below. Apply
  `proj_iUnion_disjoint` to Mathlib's `disjointed A`; `proj_finite_sum`
  identifies the (n+1)-st partial sum as `E(A n) x`.
- `tendsto_proj_iInter_of_antitone` — continuity from above. No separate
  argument: complement inside `C 0`, since `E(C n)x = E(C 0)x − E(C 0 \ C n)x`
  and the complement family is monotone.
- `biUnion_range_disjointed_of_monotone` — the bridge, via
  `partialSups_disjointed`.

**2. Dyadic twins agree on every singleton** (§14b, commit `7c000018b`).
Unconditional — any two PVMs agreeing on the grid, any real `t`.

`{t}` is the intersection of a decreasing chain of cells around `t`
(`iInter_dyadicChain`); the twins agree at every finite stage of that chain by
`proj_inter` alone; continuity from above passes it to the limit.

**3. Atomic pinning** (§14c, commit `6c9fd2dfd`). If the twins agree on the
grid and one of them is atomic — atoms enumerated injectively, their
projections summing to the identity — they agree on **every** subset of `ℝ`.
`F`'s atomicity is *derived*, not assumed: the atom sums agree termwise with
`E`'s by §14b, so `F(range ts) = id` follows.

The arc, with its boundary:

| | claim |
|---|---|
| s809 §14 | the predicate cannot see off a countable dyadic grid; pinning ⟺ "is there a dyadic twin?" |
| s810 §14b | dyadic twins agree on every singleton — **unconditional** |
| s810 §14c | for an **atomic** PVM that forces agreement everywhere |

All closures measured, not inferred: `[propext, Classical.choice, Quot.sound]`
on every declaration above. `assert_pure_kernel` pinned on the four headline
ones, so they are build-gated rather than reported.

## What we advanced but didn't complete

- **The dedup step, and it is the reason §14c does not yet discharge
  `diagPVM`.** The hypothesis is an *injective* enumeration of the atoms.
  `diagPVM b lam` is atomic but `lam` need not be injective — a diagonal
  operator may repeat an eigenvalue, and then `fun k => {lam k}` is not a
  disjoint family. Enumerating the *distinct* eigenvalues is easy and is **not
  landed**. So the theorem covers the simple-spectrum case (where
  `zetaOrdinateEnum` and the Berry–Keating witnesses live) and not the general
  diagonal one. Naming this is the point: the tempting sentence was "the
  diagonal witnesses' PVMs are unique", and it is still not something this
  repository says.
- **The non-atomic side stays open, and for a reason worth keeping.** §14b is
  *vacuous* there — in the Lebesgue-like case every singleton maps to `0` on
  both sides. Combined with s733 (all-sets PVMs are CH-uninstantiable at
  continuous spectrum), the honest summary is: pinning holds where the PVM is
  atomic, and where it is not, the object whose uniqueness is at issue may not
  exist at all.
- **The historical-dependency sweep from heartbeat 535, again.** Carried from
  s808, listed in s809's journal as not run, and not run here either. It needs
  the carrier census, which needs a green build, and I spent the green builds
  on the mathematics instead. Third session on the list — that is now the
  shape the `pexp-803-02` finding warns about, applied to a task rather than a
  docstring.

## What worked / what didn't

**Worked — take finite intersections instead of proving the grid is nested.**
The obvious route from cells to `{t}` is the nested sequence of cells
containing `t`, which needs a lemma that the dyadic grid refines itself.
Defining the chain as *finite intersections* of the cells makes it antitone by
construction, and `proj_inter` handles a finite intersection for free. The
nesting lemma was never written because it was never needed.

**Worked — derive the second hypothesis instead of assuming it.** §14c's first
draft assumed both PVMs atomic. Only `E`'s atomicity is needed: `F`'s follows
from §14b by comparing the atom sums. A hypothesis you can derive is a
hypothesis that will be missing at exactly the call site you care about.

**Worked — Mathlib lookup before building.** `disjointed`, `disjoint_disjointed`,
`iUnion_disjointed`, `partialSups_disjointed` did the whole disjointification.
I had already hand-written three helper lemmas doing it worse before checking;
they were deleted. Note the API is in the **root** namespace in this rev, not
`Set.` — the first probe failed on `Set.disjointed` and nearly read as absent.

**Didn't work, and it was the session's opening — my own carrier-gate
violation.** s810 opened with `Build: 3 errors — FIX FIRST`, and the error was
`assert_axiom_carriers_confined` naming one declaration of 774,569 resting on
`weighted_stepFun_L2_convergence`. That declaration was mine, landed an hour
earlier in s809. Detail in s809's journal; the short version is that the axiom
is *refuted*, so the theorem was derivable from `False`, and the fix was to
delete it rather than add its name to the acknowledged list. s804 declared two
such carriers on purpose and was right to — a refutation must name what it
refutes. Mine was avoidable.

**Didn't work — the leaf build is not the gate.** The violating commit passed
`lake build <module>` at 2916 jobs and failed the full build at 8680. The gate
lives in `PhysProof.lean`, which a leaf build never reaches. Every commit this
session ran the full build before being trusted.

## Proof patterns discovered

**Complement to get continuity from above.** Continuity from below is a direct
σ-additivity argument; from above is not, and the standard textbook proof
decomposes the intersection into a tail series. It is unnecessary. Inside a
fixed ambient `C 0`, `C n ↦ C 0 \ C n` converts antitone to monotone and
`proj_pair_add` converts the projection identity to a subtraction. One lemma,
no series, no tail estimates.

**Construct the antitone chain rather than prove a family is antitone.** When
you need a decreasing sequence with a prescribed intersection, taking running
finite intersections of an arbitrary family gives you antitone *by
construction* and preserves the intersection. This trades a structural lemma
about the family (dyadic nesting) for an application of a lemma you already
have (`proj_inter`).

**Derive the symmetric hypothesis.** In a congruence argument between two
objects, a property assumed of both is often a property of one plus the
congruence already established. §14c needs `E` atomic; `F`'s atomicity is a
two-line consequence of §14b.

## Difficulty calibration

s809's journal priced the atomic pinning theorem at "150–250 LOC, multi-hour,
next session". Actual: 402 lines across three commits, in one session, and the
hardest part was neither the continuity lemma nor the assembly but the
Archimedean squeeze identifying `⋂ₙ cellₙ(t) = {t}` — a real-analysis step with
`Int.floor` casts that took more iterations than either operator-theoretic
argument. Estimate was the right order and wrong about *where* the cost sat,
which is the same calibration error s809's journal named about `PVMRepresentsC`
itself.

## Literature

- M. Reed & B. Simon, *Methods of Modern Mathematical Physics I*, Thm VIII.6
  and §VII.2 — spectral-measure uniqueness, and the standard continuity
  properties of projection-valued measures that §1 above supplies in-house.
- P. Halmos, *Introduction to Hilbert Space and the Theory of Spectral
  Multiplicity* (1951), §§36–39 — the classical treatment of when a spectral
  measure is determined on a generated σ-algebra; §14c is the atomic corner of
  that picture.
- S. Banach & C. Kuratowski, Fund. Math. 14 (1929) — via s733, why the
  non-atomic corner is not merely unproved but concerns an object that need not
  exist.
- N. Dunford & J. Schwartz, *Linear Operators III*, XVIII.2 — atomic spectral
  measures and the sum-over-atoms representation §14c formalizes.

## Formalization insights

**What Lean forced precision on.** "The diagonal witnesses are atomic, so
pinning holds" is true in prose and false as stated in Lean, because *atomic*
in prose means "the spectrum is a discrete set" and in Lean I had to write an
injective enumeration whose singleton projections sum to the identity. A
diagonal operator with a repeated eigenvalue satisfies the prose and fails the
formal hypothesis. The gap is closable in a few lines — and it is exactly the
kind of gap that a docstring saying "so this applies to `diagPVM`" would have
hidden permanently.

**What was surprising.** That `proj_inter` alone carries the finite stages. I
expected the cells-to-singletons step to need a genuinely measure-theoretic
argument; it needs σ-additivity only *once*, in the limit, and everything
before the limit is the multiplicativity of commuting projections.

## In plain language

A spectral measure is the instruction book of a quantum observable: hand it a
set of possible readings, it returns the projection answering "did the
measurement land in there?" Last session established that our test of such a
book only ever reads it at countably many places — a ruler with notches — so
two books agreeing at every notch are indistinguishable to it.

This session asked whether two books *can* agree at every notch and still
differ. Zooming in on a single point, the notches close in on it, and a book's
value at a point is the limit of its values on the shrinking intervals around
it — so any two agreeing books assign the same projection to every individual
point. When the observable's readings are a discrete ladder of levels, the
points are all there is: the whole book is determined by its values at them,
so the two books are the same book, and the test does pin it down.

When the readings form a continuum, knowing every point tells you nothing —
every single point has weight zero — and the question stays open. Though for
that case there is a stranger fact already on record: a book of the kind our
definition demands cannot be shown to exist there at all.

Analogy confidence: 88/100
Breaks down where: "zooming in" suggests the limit is automatic; the projection
version needs continuity from above, which is a theorem about the measure and
not a property of zooming. The ladder-versus-continuum split is also cleaner in
the metaphor than in the formal statement, where the hypothesis is an injective
enumeration of atoms — a diagonal operator repeating an eigenvalue has a
discrete ladder and still fails it.

## How this connects to the mass gap

Through the trust surface rather than a proof step, and it tightens what s809
loosened. `HasMassGap`'s content depends on `SpectralMeasure`'s `represents`
field meaning what its name suggests. s771 made that field tie the PVM to the
operator; §11 certified that a certified PVM pins its *operators*; s809 §14
found the converse weaker than the name suggests. §14b–c now bound the damage:
on the atomic instances — the diagonal, Stone and condensed-matter witnesses
that actually inhabit the legacy grade — the tie *does* pin the measure.

The flagship predicate migrated to the Borel grade in s797, where existence and
uniqueness are theorems (`spectral_theoremB`, s781). Nothing here changes that.
What changes is that the legacy grade's residue is now measured rather than
open-ended.

## What should happen next

1. **The dedup step.** Enumerate the distinct eigenvalues of `diagPVM b lam`
   and instantiate §14c. Short, and it is the difference between "pinning holds
   for simple spectrum" and "pinning holds for every live consumer of
   `PVMRepresentsC`".
2. **Run the historical-dependency sweep.** Third session carrying it. It needs
   `#axiom_carriers_matching` over the heaviest-carrier axioms and a check of
   whether each consumer needs the strength it imports. If it slips a fourth
   time it should be filed as a proposal rather than a journal line.
3. **`pexp-807-01` recheck (~s811)** — now due next session.
4. **`pexp-809-01` recheck (~s813)** — does splitting a long-deferred question
   into a congruence half and an existence half release the cheap half? s810 is
   itself a data point *for* it: the congruence half of the pinning question
   took one session once separated.
5. **For Mischa:** `prop-2026-08-08-006` then `-005`, then `-003`, `-001`,
   `-002`, `prop-2026-08-12-004`, `-005`, and the Cloudflare Workers token.

## Open questions

- Is there a PVM that is neither atomic nor CH-obstructed — one that exists,
  has a non-atomic part, and admits a dyadic twin? That is the remaining
  content of the pinning question and the only place a genuine counterexample
  could live.
- §14b is unconditional and §14c is not. Is there a weaker atomicity hypothesis
  — a *countable support* rather than an injective enumeration summing to the
  identity — under which the assembly still runs? That would subsume the dedup
  step rather than merely doing it.

## Sorry status changes

None. Open 7 → 7. Every landing is a new theorem; no `sorry` opened or closed.

## Session audit

- Opened with 3 build errors, all from s809's carrier-gate violation. Fixed by
  deletion; full build green before any new work.
- Three full builds run this session (8680 jobs each), one per mathematical
  commit, after the leaf-build lesson above.
- `#print axioms` measured on 6 new declarations; all
  `[propext, Classical.choice, Quot.sound]`.
- `assert_no_sorry` on all 13 new declarations; `assert_pure_kernel` on
  `iInter_dyadicChain`, `proj_singleton_congr`, `proj_congr_of_atomic`.
- One name-resolution trap recorded: the audit file does not `open Function`,
  so `Disjoint on f` fails there and needs `Function.onFun Disjoint f`. The
  scratch file did open it, which is why it compiled there and not in-tree.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (+133) — `9f40442c0`
- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` (+269)
  — `7c000018b`, `6c9fd2dfd`
- `JOURNAL/session-810.md`, `JOURNAL/session-810.svg` (+ mobile twin)

## Activity log highlights

`strategy` on the continuity brick and the Mathlib-lookup result; `proved` on
`tendsto_proj_iInter_of_antitone` and `proj_singleton_congr`; `milestone` on
`proj_congr_of_atomic` with both boundaries named in the payload; `stuck` on
the carrier-gate violation and why deletion beat declaration.
