# Session 832 — 2026-08-12

## Goal

Open `scalarMeasure_agree_Ico_of_represents` — the journals' unanimous #1 for
four consecutive sessions, never once opened — and run the retype test s831
mandated: *read the proof for a lemma about `integralUnbounded` before pricing
it; the base rate for "this is a retype" is 2 for 2 this run.*

**Outcome:** the target is not a sorry and not a retype. It is a private
**axiom** whose stated blocker was built in-house fifty sessions ago, and whose
exact content was already proved — pure kernel — as an **anonymous step inside
another theorem's proof body**. Two theorems landed naming it; eight stale
"skip: transitive sorry" guard reasons measured false and eight guards
switched on; one deletion proposal filed with the full chain measurement;
one audit section (§14g) landed with seven `assert_pure_kernel` pins.
0 sorrys closed, 0 sorrys opened.

## What we proved

**`BoundedTransformLift.scalarPVMMeasureB_agree_of_representsBW`**
(`Analysis/SpectralTheory/SpectralUniqueness.lean`, 4 lines) — two Borel PVMs
representing the same self-adjoint operator at weak-operator grade induce the
**same** diagonal spectral measure at every state. Proof body is the anonymous
`have hμ` from `spectral_uniqueBW` verbatim: `measure_ext_of_integral_resolvent_eq`
composed with `integral_resolvent_eq_of_representsBW`. `assert_pure_kernel`.

**`BoundedTransformLift.scalarPVMMeasureB_Ico_agree_of_representsBW`**
(6 lines) — the same agreement on `Set.Ico a b`. This is the **literal
conclusion of the legacy private axiom** `scalarMeasure_agree_Ico_of_represents`,
at the successor grade, and without the axiom's `a < b` side condition.
`assert_pure_kernel`.

Neither adds mathematics. That is the finding, not a caveat: the mathematics
landed in sessions 775–781 and was unreachable because the connecting
statement had no name.

**Eight sorry-regression guards switched on** in `SpectralTheorem.lean`
(`integralUnbounded_idℂ_eq_of_represents`, `norm_tfc_idℂ_eq_of_represents`,
`spectralMeasure_unique`, `proj_eq_of_represents`,
`scalarMeasure_diag_eq_of_represents`, `bounded_integrals_agree_of_represents`,
`resolvent_integralBounded_agree`, `ib_resolvent_left_inverse`). Every one was
commented out with the reason "skip: transitive sorry". Measured with
`Lean.collectAxioms`: `sorryAx` appears in **none** of the eight closures.
What they carry is axioms, which `assert_no_sorry` does not object to. All
eight now pass.

**`SpectralGeneralCaseAudit.lean` §14g** — the chain measurement as an
in-tree section with seven `assert_pure_kernel` pins on the replacement side.

## What we advanced but didn't complete

**The deletion itself.** `prop-2026-08-13-001` is filed (level 2) with the
full measurement, not executed. The s826 standing authorization covers "the
whole `weighted_stepFun_L2_convergence` retirement road", but it names four
specific proposals and this is a different chain; the two precedents
(`prop-2026-08-12-007`, `-013`) were both filed and approved before execution.
Build-then-delete (s830/s831) is already satisfied — the replacement landed
and built clean a commit ahead of any deletion.

**The clamp-grade migration as planned.** `prop-2026-08-12-009` says "restate
the uniqueness chain over `PVMRepresentsC`". §14g's Finding 1 says the chain
does not migrate as a unit: four of its members are *about* `integralUnbounded`
/ `integralBounded`, so a clamp-grade statement about them is a different
theorem, not a retype. Finding 4 says the replacement for the chain's *head*
is Borel (`RepresentsBW`), not clamp. The clamp grade replaces the foot (s828);
the Borel grade replaces the head. The proposal's one-sentence plan is not
wrong, it is under-resolved, and §14g is the resolution.

## What worked / what didn't

**Worked — opening the thing.** Four sessions of carried price estimates
("MEDIUM, ~120 lines, restate over `PVMRepresentsC`, lean on
`resolventFun_continuous`") were written by sessions that never opened the
declaration. The first line of the declaration is `private axiom`. Everything
downstream of "it's a sorry we need to prove" was inherited, not measured.

**Worked — measuring instead of reading.** The chain is `private`, so
`#print axioms` by ident is impossible from outside the module. A 40-line
`collectAxioms` scratch probe, string-addressed on the name tail, produced the
whole table in one run — including the fact that the Borel successor chain is
pure kernel end to end, which is what turned a documentation finding into a
landable brick.

**Worked — reading the proof, as instructed.** The retype test did fire; it
just fired negative. `ib_resolvent_left_inverse`'s proof consumes
`E.integralBounded_indicatorBdd_tendsto` at a load-bearing step (line 1723) —
a **refuted** axiom. So this link is not a retype and never could be: it is
warrant-empty in its proof as well as in its type. That is the base rate
breaking at 2-for-3, and breaking informatively.

**Didn't work — the plan I nearly executed.** My first instinct after reading
the two predicate definitions was to restate the axiom over `PVMRepresentsC`
and call it a retype. That would have been fraud of a specific kind: trading a
contaminated-but-stated warrant for a pure-but-unstated one. The axiom's
warrant is the Herglotz/Stieltjes route through resolvent agreement; at clamp
grade that route is not proved, so a clamp-grade restatement asserts something
whose justification does not exist. Checking *what the axiom's docstring claims
as its warrant* is what stopped it — and that same check is what found the
warrant already built.

## Proof patterns discovered

**An unnamed proof step is the fourth form of the unreachable-proved-fact
wall.** The family: s821 a needed lemma declared `private`; s797/s821 the
cross-**grade** version (an all-sets lemma with no Borel twin); s826 an
anonymous `example` with no name at all; and now an intermediate `have` inside
a proof body.

The first three are visible to `grep` — the name exists somewhere in the tree.
This one is not. The statement occurs nowhere as a declaration, so every search
returns nothing and every reader concludes it has to be built. The detection
rule is mechanical and cheap: **when a docstring says a fact is unavailable,
grep the *proofs* of the theorems that would need it, not the declarations.**

**Corollary for pricing.** "Not in Mathlib" and "not in this repository" are
different claims, and a docstring that asserts the first is usually asserting
the second by implication. Both are checkable in a minute. Neither had been
checked here in fifty sessions.

## Difficulty calibration

| Target | Carried estimate | Actual |
|---|---|---|
| `scalarMeasure_agree_Ico_of_represents` at clamp grade | MEDIUM, ~120 LOC, "possibly much less" (s828–s831) | Mis-typed: not a sorry, an axiom. The *content* was 10 lines of extraction; the *plan* was wrong in kind, not in size. |
| `ib_resolvent_left_inverse` retype | implied trivial by "predicate swap" framing | Impossible as a retype — proof consumes a refuted axiom at a load-bearing step |
| Borel successor availability | unknown / unconsidered | Complete, sorry-free, pure kernel since s781 |

The carried estimate was not too high or too low. It was an estimate of the
wrong object, and it survived four sessions because each session re-listed it
from the previous journal's tail rather than from the file.

## Literature

- **Reed, M. & Simon, B.**, *Methods of Modern Mathematical Physics I:
  Functional Analysis*, Academic Press (1972), Thm VIII.6 — uniqueness of the
  spectral resolution for an unbounded self-adjoint operator. The theorem the
  legacy chain axiomatizes and the Borel chain proves.
- **Schmüdgen, K.**, *Unbounded Self-adjoint Operators on Hilbert Space*,
  Graduate Texts in Mathematics 265, Springer (2012), Thm 5.8.
  DOI 10.1007/978-94-007-4753-1 — the Herglotz/Stieltjes route this axiom's
  docstring cited as unformalisable.
- **Nevanlinna, R.** (1922), *Asymptotische Entwicklungen beschränkter
  Funktionen und das Stieltjessche Momentenproblem* — the representation
  theorem behind the Poisson-kernel inversion `SpectralUniqueness.lean`
  implements as `integral_poisson_eq_im_integral` →
  `integral_poissonKernel_eq_arctan`.
- **Banach, S. & Kuratowski, C.** (1929), *Sur une généralisation du problème
  de la mesure*, Fund. Math. 14, 127–131 — the s733 result that makes the
  legacy chain's all-sets `ProjectionValuedMeasure` uninstantiable at
  continuous spectrum under CH, and therefore makes the Borel grade the only
  successor worth having.

## Formalization insights

**What Lean forced precision on.** That the two predicates differ *only* in
which integral they name — `PVMRepresents` says `pvm.integralUnbounded idℂ`,
`PVMRepresentsC` says `clampedIntegralUnbounded pvm`, and both are
domain-equality plus weak agreement — makes "restate over the other predicate"
look like a mechanical substitution. It is mechanical only where the
*conclusion* is grade-neutral. Lean makes that split visible immediately: a
theorem whose conclusion names `integralUnbounded` cannot have its hypothesis
swapped and stay the same theorem, because the object it is about is still
there in the goal.

**What was surprising.** That the chain is *entirely private*. Ten of eleven
declarations, including the capstone `spectralMeasure_unique`, are `private`
— which means the four-session-old migration plan was a plan to migrate code
that nothing outside one file can even refer to. The migration's cost was
being priced against a public API that does not exist.

**A second-order surprise.** `assert_no_sorry` and `assert_pure_kernel` say
different things, and eight comments in this file conflated them. "Skip:
transitive sorry" was written when these results genuinely routed through
sorries; the sorries later became axioms (and two of those axioms were later
refuted), and nobody re-ran the guard. The instrument was available the whole
time and cost one build to run.

## In plain language

A quantum observable — energy, position, momentum — is described by an
operator, and the spectral theorem says you can take that operator apart into
the values it can actually return, each with a gate that asks "is the answer in
*this* band?". The theorem has two halves: such a decomposition exists, and
there is exactly one of it.

PhysProof has carried the *uniqueness* half as an assumption since session 219,
with a note attached explaining that the classical proof needs a piece of
complex analysis nobody had written in Lean. That piece was written here, in
this repository, fifty sessions ago — in the file next door. The two pieces
never met because the sentence connecting them was inside somebody's proof,
with no name on it, and a search for a fact by its statement finds nothing when
the statement was never declared.

Today's work proved nothing new. It put a label on a jar that was already full,
so the rest of the library can ask for it by name.

*Analogy confidence: 88/100.* Where it breaks: "the same fact" is doing real
work in that sentence. The built theorem lives one grade up — over Borel
projection-valued measures rather than all-sets ones — and it does not *imply*
the old statement. It is the honest form of what the old statement was reaching
for, in a setting where the object the old statement quantifies over cannot
exist at all when the spectrum is continuous.

## How this connects to the mass gap

The Clay statement needs a Wightman theory, and a Wightman theory needs a
Hamiltonian with a spectral decomposition — `T = ∫ λ dE(λ)` — plus the fact
that the decomposition is unique, since "the mass gap of `T`" is a statement
about *the* spectral measure, not about whichever one you happened to build.
The uniqueness half was an axiom on this road. It is a theorem, at the grade
the flagship predicate already rides (`SpectralMeasureB` / `HasMassGapB`,
s797), and as of today the specific measure-level step is citable by name.

The narrower Clay-road consequence is subtractive and worth stating plainly:
eleven declarations resting on two refuted axioms sit in the spectral layer
carrying no warrant, and their replacement is built. Removing them (filed as
`prop-2026-08-13-001`) makes the road's own account of itself true, which is
the only kind of progress a warrant-empty chain can contribute.

## What should happen next

1. **`prop-2026-08-13-001`** — the deletion. Fully measured, replacement
   landed, carrier gate is the check. One iteration once approved.
2. **`prop-2026-08-12-009` needs its plan replaced, not executed.** §14g
   Findings 1 and 4 supersede its one-sentence migration description. Either
   amend it or close it in favour of `-001` plus the s828 clamp foot.
3. **The real open question on this road** (below) — whether `RepresentsBW`
   reaches the operators the legacy chain was written for.
4. **For Mischa, unchanged:** `prop-2026-08-08-003` (the `horizontalLift` ODE
   axiom pair, Mischa's stated ordering) ahead of `prop-2026-08-08-006`; then
   `prop-2026-08-12-011`, still the cheapest honesty item on the queue.

## Open questions

**Does the Borel grade reach the operators the legacy chain was written for?**
`spectral_theoremB` requires `[Nontrivial H]` and gives existence-and-
uniqueness of a Borel PVM at `RepresentsBW`. The legacy chain quantified over
all-sets PVMs, which s733 says cannot exist at continuous spectrum under CH.
So the successor is strictly better where both are defined — but "where both
are defined" has not been characterised, and the diagonal / band-gap witnesses
that actually instantiate the clamp grade have not been checked against
`RepresentsBW`. This is the question that decides whether the deletion is a
clean substitution or a narrowing.

**Is `integralBounded_indicatorBdd_tendsto` false at the identity symbol?**
The s803 refutation used a symbol that blows up off the dyadic grid. The one
instance the uniqueness chain consumes is `f = idℂ`. If that instance is true,
`ib_resolvent_left_inverse` has an honest proof waiting behind a restatement of
the axiom to bounded symbols — which would matter for the *Borel* road too,
since the same window-exhaustion step appears there as
`tendsto_proj_Ico_to_id`. Probe, not plan.

## Sorry status changes

None. Open 7, done 684 — unchanged. The session's work was axiom-side and
guard-side, not sorry-side: 2 new pure-kernel theorems, 8 guards switched on,
7 pins added, 0 sorrys touched.

## Session audit (22 dimensions)

Build clean (targeted: `SpectralUniqueness`, `SpectralGeneralCaseAudit`, and
`SpectralTheorem` as its dependency; full build run at close-out). All new
assertions pass: 4 `assert_no_sorry` + 2 `assert_pure_kernel` in
`SpectralUniqueness.lean`, 8 `assert_no_sorry` in `SpectralTheorem.lean`,
7 `assert_pure_kernel` in `SpectralGeneralCaseAudit.lean` §14g. The two-sided
carrier gate in `PhysProof.lean` is unaffected — both new theorems are pure
kernel, so neither joins the confined carrier set.

## Files modified

- `PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean` — 2 new theorems,
  1 import, 1 probe, 4 guards; `spectral_uniqueBW` now calls the named step
- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §14g
  (measurement + 7 pins)
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` — axiom docstring
  repaired (stale blocker), 8 guards switched on, stale reasons corrected
- `.proposals.json` — `prop-2026-08-13-001`
- `JOURNAL/session-832.md`, `JOURNAL/session-832.svg`,
  `JOURNAL/session-832.mobile.svg`

## Activity log highlights

- `strategy` — the target is a private axiom, not a sorry; the retype test has
  to become a warrant test
- `discovery` — the chain splits by statement grade: four grade-neutral, four
  about the measurable integral
- `discovery` — the axiom's named blocker was built in-house in s775–s781
- `discovery` — the replacement was an anonymous `have`; named, pure kernel
- `pattern` — an unnamed proof step is the fourth form of the
  unreachable-proved-fact wall
- `connection` — the uniqueness half of the spectral theorem has been a theorem
  on this road since s781; what was missing was a name
