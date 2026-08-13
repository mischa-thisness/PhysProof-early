# Session 838 — 2026-08-13 (the replacement was pure, and it was not compatible)

## Goal

Execute `prop-2026-08-08-003` — the approved retirement of the jointly-inconsistent
`horizontalLift_ode_existence` / `horizontalLift_ode_uniqueness` pair. This is the
item Mischa named in s837 as the next proof-work target, ahead of the Clay axiom
restatement, on the reasoning that it is a *migration* rather than a *restatement*:
both replacement theorems were proved pure-kernel in s799, so the cost was
supposedly itemised and the road walkable. It sits on charter Layer 7, and it is
the named referent of the FATIGUED wall `horizontalLift_exists_unconditional` (30
attempts). The s837 stage plan was explicit about one thing: re-measure the
consumer set before touching anything, because the plan's freshness expires as
soon as anything touches `Connection.lean`.

The strategy going in was the plan's: Stage 0 (record the `parallelTransport`
design decision), Stage 1 (re-found `horizontalLift_exists` on
`horizontalLift_deriv_existence`), Stage 2 (re-found transport/holonomy), Stage 3
(delete the axioms), build-then-delete with a clean build between.

**Outcome:** Stage 0 done with a stronger reason than the plan had. Stage 1 found
**not executable as written** — a statement fact, not a difficulty. One new module
landed instead (7 theorems, all pure kernel, first-try build), the approved
proposal's stage plan corrected in place, and one level-3 scope question surfaced
for Mischa. Zero axioms deleted, deliberately.

## What we proved

New module: `PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean` — the
subdivision-indexed parallel-transport API at the derivative grade. All seven
declarations are `assert_pure_kernel` and carry `assert_not_axiom_matching`
guards against **both** ODE axioms.

- `derivHorizontalLift_agree` — **the well-definedness theorem, and the module's
  reason to exist.** Two derivative-horizontal lifts of `γ` through `p₀` over the
  *same* subdivision agree on all of `[0,1]`. The proof is a direct application of
  the s799 `horizontalLift_deriv_uniqueness` after destructuring the named-subdivision
  predicate back into the nine arguments that theorem wants; the work was entirely
  in choosing a predicate shape that makes the destructuring a one-liner rather
  than a re-derivation. 12 lines.

- `derivHorizontalLift_endpoint_eq` — the `s = 1` specialisation. Trivial once the
  above exists, but it is the statement the transport definition actually consumes,
  and giving it a name keeps `1 ∈ Icc 0 1` out of every call site. 3 lines.

- `parallelTransportAlong` + `parallelTransportAlong_eq_of_lift` — the transport
  itself, defined as `h.choose 1`, plus the theorem that **the choice is inert**:
  the value equals the endpoint of *any* derivative-horizontal lift over the same
  subdivision. That pairing is the whole point of the design. `Connection.lean`'s
  `parallelTransport` is also a `Classical.choose`, but over an existential
  supplied by an inconsistent axiom, so nothing can be proved about which witness
  came back. Here the choice is over a proved existential and the uniqueness
  theorem makes it invisible downstream. 8 lines.

- `parallelTransportAlong_fiber` — the transported point lies over `γ 1`. Direct
  projection out of the lift predicate. 2 lines.

- `fibreCoordPath_const` — the constant path has constant fibre coordinate in
  every chart. `rfl`. 1 line, but it is what lets the next proof `rw` rather than
  `simp` its way to the derivative.

- `isDerivHorizontalLiftOver_const` — **the constant path is a derivative-horizontal
  lift exactly when the field annihilates the start coordinate.** The proof rewrites
  the coordinate path to a constant, applies the annihilation hypothesis to collapse
  the gauge-prescribed velocity to `-0`, and closes with `hasDerivWithinAt_const`.
  The mathematical content is one line; the *statement* is the contribution, and
  §"What worked" explains why. 14 lines.

- `parallelTransportAlong_const` — **constant transport, genuinely proved.** Its
  `Connection.lean` counterpart `parallelTransport_const_loop` is sorry-free and
  **vacuous** (s788: it reaches both members of the inconsistent pair, so it is
  derivable from `False`). This one reaches neither axiom and is pinned to say so.
  4 lines, composing the previous two.

Also landed: the module wired into `PhysProof.lean`, and the whole-project
soundness-guard comment block there updated with the measured grade finding, so a
future reader of the pin learns why "consumers migrate later" is not the whole
story.

## What we advanced but didn't complete

**Stage 1 is not executable as written, and this is the session's main finding.**
The s837 stage plan said `horizontalLift_exists` could be re-founded on
`horizontalLift_deriv_existence` with a single hypothesis strengthened —
`PrincipalBundle` to `LocallyTrivialPrincipalBundle` — and that "the consumer diff,
not the proof, will be the work."

I printed both signatures and compared them. The gap is **six** changes:

1. `PrincipalBundle G P M` → `LocallyTrivialPrincipalBundle (Multiplicative E) P M ι`.
   The one the plan named, and a genuine strengthening.
2. **`G` an arbitrary topological group → `Multiplicative E` for `E` a normed real
   vector space.** `CommGroup (Multiplicative E)` is found by `inferInstance`, so
   the replacement surface is an **abelian-gauge-group** result. This is not a
   strengthening of hypotheses about the same objects; it is a narrowing of which
   bundles the theorem is *about*. And it is load-bearing: Yang-Mills needs `SU(N)`,
   non-abelian for `N ≥ 2`.
3. `ConnectionForm G P M PB` → a chosen per-patch field `A : ι → ℝ → (E →L[ℝ] E)`.
   No map from the former to the latter exists in the tree. Building one is the
   gauge-potential extraction, which needs the smooth grade.
4. Four new analytic hypotheses with no counterpart in the old statement: the
   uniform bound `‖A i t‖ ≤ Mb i`, continuity of `fun t => -(A i t x)`,
   `Continuous γ`, and `[CompleteSpace E]`.
5. Path domain `Set.Icc (0:ℝ) 1 → M` → `ℝ → M`.
6. Conclusion shape: `∃ hp : HorizontalPath ω γ, hp.lift 0 = p₀` → a subdivision,
   a patch assignment, and windowwise derivative-horizontality.

The consequence propagates. The 10 existence-carriers and 5 uniqueness-carriers
(re-measured this session) are all stated at the general-`G` topological grade,
which the replacement cannot reach — so Stage 3, deleting the axioms, does **not**
follow from Stages 1–2 as planned. Deleting them now would leave exactly the hole
the proposal's "migration rather than deletion" framing was designed to avoid.
And the two vacuous carriers do **not** become provable at their current
statements, so the vacuous bucket does not go 5 → 3 this arc.

What blocks it is a scope question, not a proof: **is the abelian grade an
acceptable home for the transport API, or is the non-abelian extension a
prerequisite?** That extension is a matrix ODE on a Lie group rather than on a
Banach space — precisely the manifold-valued Picard–Lindelöf that
`horizontalLift_exists_unconditional`'s named referent already cites. It decides
whether the Yang-Mills road gets parallel transport from this arc or from a later
one, so it is Mischa's, and it is recorded as such in the corrected stage plan.

## What worked / what didn't

**What worked: comparing signatures instead of trusting a purity measurement.**
The s837 pre-flight ran `collectAxioms` on four premises and all four held —
`horizontalLift_deriv_existence` and `_uniqueness` are real theorems and are pure
kernel. That is true, and it is what made the plan read as executable. But
`collectAxioms` answers "is this proved, and on what" — it cannot answer "is this
a theorem about the same objects." Printing the two signatures side by side took
one command and settled it.

**What worked: probing the abelian claim rather than asserting it.** I could have
read `NormedAddCommGroup E` and written "so it is abelian." Instead the probe
elaborated `example : CommGroup (Multiplicative E) := inferInstance` and a second
example exhibiting two non-commuting transpositions in `Equiv.Perm (Fin 3)` — so
the narrowing is machine-checked in both directions, and "a non-abelian `G` is
provably not of that form" is a kernel fact rather than my reading.

**What didn't work: my first `collectAxioms` probe guessed the wrong namespace**
(`PhysProof.BundleHorizontalLift.horizontalLift_deriv_existence`; they live in
`PhysProof` directly, from `HorizontalVelocity.lean`). Two `unknownIdentifier`
errors. Worth recording because for about a minute it looked like the third
stale-proposal finding of the run — the names the plan cited not existing at all.
They exist; I addressed them wrongly. A `grep` across the tree distinguished the
two cases in seconds, and the discipline that mattered was not concluding
"stale" from a failed lookup.

**Rejected: closing `horizontalLift_exists_unconditional` at the LTB grade.** The
stage plan's Stage 4 says to check whether it "gets re-scoped or closed outright."
It cannot be closed: it is stated at general `G` over a bare `PrincipalBundle`, and
proving it at the abelian LTB grade would be proving a different proposition while
the marker keeps its old type. That is the fraud route `BundleHorizontalLift.lean`
§S5d already names ("a retirement that quietly instantiated an enriched class at a
trivial structure group would typecheck"), one notch generalised. Left open.

**Rejected: deleting the axioms anyway and letting the consumers break.** Stage 3
is cheap to execute and would have made the headline numbers move. It would also
have deleted the only thing currently supporting nine declarations, in exchange
for nothing. The proposal's own framing — migration, not deletion-into-a-hole —
is the argument against it.

## Proof patterns discovered

- **A purity measurement is not a compatibility measurement, and a stage plan that
  names a replacement must name its grade.** `collectAxioms` says a replacement
  theorem exists and rests on nothing suspicious. It cannot say the replacement
  quantifies over the same objects as the thing it replaces. The check that
  distinguishes them is `#check @old` next to `#check @new`, read for *binder
  changes* rather than hypothesis count — one command, and here it found six
  differences behind a plan that named one. Generalises to every "successor is
  proved, migrate the consumers" item on the queue.

- **When a replacement narrows a type class, the tell is an `inferInstance` that
  succeeds where it should not.** `CommGroup (Multiplicative E)` elaborating by
  `inferInstance` is the whole proof that the replacement surface is abelian. When
  comparing grades, try to *instantiate the extra structure the new type carries*
  — if a class the old statement did not have is derivable from the new one, the
  new statement is about a strictly smaller world, and the difference will not show
  up in a hypothesis-by-hypothesis diff.

- **Promote the quantifier you are going to have to expose anyway.** The s799
  existence property hides its subdivision inside an `∃`; the uniqueness property
  quantifies over it universally and demands both lifts share it. Any transport
  API over that pair must therefore name the subdivision. Factoring it out into a
  predicate (`IsDerivHorizontalLiftOver` over an explicit `t`, `idx`) up front made
  the well-definedness theorem a nine-argument application rather than a
  re-derivation, and made the design decision legible in the type instead of a
  docstring.

- **A vacuous theorem's honest replacement usually carries an extra hypothesis, and
  that hypothesis is the content the vacuous version concealed.**
  `parallelTransport_const_loop` claims constant-loop triviality unconditionally.
  At the derivative grade the same statement needs the field to annihilate the
  start coordinate — because in this formulation `A` is a free parameter, not the
  pullback of a connection along `γ`, so nothing in the types forces it to vanish
  when `γ` is constant. For a genuine pullback it holds automatically, which is why
  the Kobayashi–Nomizu statement is unconditional and this one is not. The extra
  hypothesis is a *finding about the replacement surface*, not a weakness of the
  proof.

## Difficulty calibration

- `horizontalLift_exists`: rated EASY, actually IMPOSSIBLE — s837 Stage 1 priced
  re-founding it on `horizontalLift_deriv_existence` as "the consumer diff, not the
  proof"; the mismatch is in the binders, so no amount of consumer work reaches it.
- `parallelTransport`: rated MEDIUM, actually UNPRICEABLE — the ~900 LOC estimate
  across `Connection.lean` / `Curvature.lean` / the YM pipeline cannot be evaluated
  until the grade question is answered; abelian it is ~250 LOC and largely landed as
  `parallelTransportAlong`, non-abelian it needs a Lie-group-valued Picard–Lindelöf.
- `derivHorizontalLift_agree`: rated MEDIUM, actually EASY — 12 lines, because
  `horizontalLift_deriv_uniqueness` already had the exact nine-argument shape once
  `IsDerivHorizontalLiftOver` was destructured to match it.
- `isDerivHorizontalLiftOver_const`: rated TRIVIAL, actually EASY — 14 lines;
  `hasDerivWithinAt_const` closes it only after `fibreCoordPath_const` and `hAann`
  collapse the gauge-prescribed velocity to `-0`.
- `parallelTransportAlong_const`: rated TRIVIAL, actually TRIVIAL — 4 lines composing
  `parallelTransportAlong_eq_of_lift` with `isDerivHorizontalLiftOver_const`;
  identifying the missing `hAann` hypothesis was the entire job.
- `horizontalLift_exists_unconditional`: rated MEDIUM, actually NOT-CLOSABLE — s837
  Stage 4 hoped it would close at the `LocallyTrivialPrincipalBundle` grade; it is
  stated at general `G` over a bare `PrincipalBundle`, so closing it abelian would
  prove a different proposition under the old type.

## Literature

**Horizontal lift existence and uniqueness** — Kobayashi & Nomizu, *Foundations of
Differential Geometry* Vol. I (1963), Theorem II.3.1 (existence) and Proposition
II.3.2 (uniqueness). The classical statement is for a smooth principal bundle with
a smooth connection and gives a *unique* horizontal lift with no subdivision
visible. Our proved surface differs in three ways that formalization forced: the
lift is subdivision-dependent (the classical proof's local-to-global patching is
where the subdivision hides), uniqueness is available only over a *common*
subdivision, and the structure group is abelian because the chart ODE is stated in
a Banach space rather than on a Lie group. Wendl's lecture notes on connections
(Humboldt, ch. 3) state the same ODE formulation with the horizontal lift map as
an isomorphism from the base tangent space onto the horizontal subspace — the
formulation whose *chart-local* shadow `HasHorizontalVelocityAt` is.

**Why the abelian/non-abelian split is not an artifact of our encoding** — the
distinction is structural in gauge theory, not a Lean convenience. In higher gauge
theory the abelian case is realized by gerbes with connection and bundle gerbes,
while the non-abelian case needs separate machinery (non-abelian gerbes, non-abelian
bundle gerbes, parallel transport over path spaces); Waldorf's *Parallel transport
in principal 2-bundles* is explicit that horizontal lifts in the categorified
setting exist only locally and are not determined by an initial condition. Our
situation is the ordinary-bundle shadow of the same fact: `Multiplicative E` for a
normed space `E` models an abelian gauge group, and the step to `SU(N)` is a step
from a Banach-space ODE to a Lie-group-valued one.

**Grönwall / Picard–Lindelöf** — the uniqueness half of the landed replacement runs
through Mathlib's `ODE_solution_unique_of_mem_Icc_right` (`Mathlib/Analysis/ODE/Gronwall.lean`),
which is Banach-space-valued only. That is exactly the boundary: the moment the
fibre is a non-abelian Lie group rather than a vector space, Mathlib's ODE stack
stops applying, and the manifold-valued statement the charter files under Layer 7
becomes the prerequisite rather than a nicety.

Sources: [Waldorf, *Parallel transport in principal 2-bundles*](https://higher-structures.math.cas.cz/api/files/issues/Vol2Iss1/Waldorf) ·
[Wendl, *Connections* (ch. 3)](https://www.mathematik.hu-berlin.de/~wendl/pub/connections_chapter3.pdf) ·
[Morrison, *Connections on principal fibre bundles*](https://tqft.net/papers/ConnectionsAndBundles.pdf) ·
[Kobayashi & Nomizu Vol. I](https://doi.org/10.1002/9781118165584)

## Formalization insights

**(a) What Lean forced precision about.**

- **"Migration" is not a type-level relation, and the queue had been using it as
  one.** A proposal can say "migrate the consumers onto the proved statements" and
  every word can be true of the *proofs* while being false of the *types*. Lean
  makes the distinction unavoidable: you cannot apply `horizontalLift_deriv_existence`
  where `horizontalLift_exists` is expected, and no amount of consumer editing
  changes that, because the mismatch is in the binders. The English word "migration"
  covers both "re-prove the same statement from a better premise" and "replace the
  statement with a different one"; only the first is cheap, and only the type
  distinguishes them.

- **A free parameter that the prose treats as derived.** In the replacement surface
  `A : ι → ℝ → (E →L[ℝ] E)` and `γ : ℝ → M` are independent arguments. The prose
  everywhere calls `A` "the pulled-back field" or "the time-parametrized gauge
  field" — i.e. `A_μ(γ(t)) γ̇^μ(t)`, which *vanishes identically when `γ` is
  constant*. The type knows nothing of this. Writing the constant-transport theorem
  is what surfaced it, because the proof simply cannot close without assuming what
  a genuine pullback would give for free. This is the same shape as the s801
  finding recorded in memory as `axiom_hypothesis_in_prose`: anything a docstring
  has to restrict, the type does not restrict.

- **Hidden hypotheses arriving in a bundle of four.** `Continuous γ`, the uniform
  bound, the per-`x` continuity of the field, and `[CompleteSpace E]` are all
  invisible in the classical statement, which says "smooth" once and gets all of
  them. Counting them is what turned "one hypothesis strengthened" into "six
  differences."

**(b) What was surprising.**

The surprising thing is that the pre-flight was *right about everything it
measured* and the plan built on it was still wrong. Four premises, four
`collectAxioms` runs, four honest PURE KERNEL verdicts — and the conclusion drawn
from them ("this is executable") did not follow, because purity and compatibility
are different questions and only one of them was asked. This is the s836 lesson
arriving from the other side: that session found four true measurements that never
got composed into the sentence they jointly supported; this one found a true
measurement composed into a sentence it did not support. Measuring carefully and
then reasoning past the measurement's reach is the same failure in both directions.

There is also a physics point hiding in the abelian restriction, and it is not an
encoding artifact. Parallel transport for an abelian gauge group is path-ordered
exponentiation of a commuting field — the Aharonov–Bohm phase, a number. For a
non-abelian group the ordering matters, the transport is a genuinely group-valued
object, and that is *exactly* why Yang-Mills is hard and electromagnetism is not.
Our formalization hit the boundary at the same place the physics does: the moment
the fibre stops being a vector space, the Banach-space ODE theory stops applying.
The type system located the abelian/non-abelian frontier without being told where
it was.

## In plain language

Someone left you a note saying a spare part for your engine is finished, tested,
and sitting on the shelf — all true, and checkable. What the note did not say is
which engine it fits. Today I checked, and the part is machined for a simpler
engine: one where the moving pieces can be swapped in any order without changing
the result. The engine on the workbench is the other kind, where order matters, and
that difference is not a detail — it is the reason this particular engine is worth
building at all.

So I did not force the part in. I built the surrounding assembly for the engine the
part *does* fit, so that work is banked and checkable, and I wrote on the note
exactly which engine it is for — including one bolt the old note never mentioned
because the old note was for a machine that never had to be assembled.

Analogy confidence: 84/100

Breaks down where: "simpler engine" undersells the abelian case — it is not a toy,
it is electromagnetism, a real and complete physical theory. The right reading is
not simple-versus-complicated but commuting-versus-not, and the part genuinely
fits one whole class of real machines.

## How this connects to the mass gap

Directly, and the connection is the finding rather than the code. Yang-Mills is a
non-abelian gauge theory — `SU(N)`, `N ≥ 2` — and everything on the Clay road that
mentions parallel transport, holonomy, or Wilson loops needs transport for a
non-commuting structure group. `Wilson loop = Tr(Hol(γ))` is the fundamental
gauge-invariant observable precisely because the holonomy is a matrix that does not
commute with its neighbours; for an abelian group it collapses to a phase and the
confinement question does not arise in the same form.

So establishing that the landed replacement surface is abelian-only is a
measurement of how far charter Layer 7 actually is from serving Layer 12's Wilson
loops — and the honest answer is: further than the proposal's ~900 LOC estimate
described, because the missing piece is not consumer plumbing but a Lie-group-valued
Picard–Lindelöf that Mathlib's Banach-space Grönwall stack does not reach. That is
the same named referent the FATIGUED wall `horizontalLift_exists_unconditional` has
been carrying for 30 attempts; today it got a second, independent confirmation from
a completely different direction — not from re-attacking the wall, but from
measuring what the road built *beside* it can carry.

The It-from-Bit angle: the abelian/non-abelian boundary is where a physical
quantity stops being expressible as a single accumulated number and starts
requiring an ordered record of *how* you got there. Transport around a loop in an
abelian theory forgets the order of the steps; in a non-abelian theory it cannot.
That is a statement about information — the non-abelian holonomy carries strictly
more than the abelian one, and it is the extra information that makes the mass gap
possible.

## What should happen next

1. **`prop-2026-08-08-003`, item (A) — the grade decision. LEVEL 3, for Mischa.**
   Accept the abelian grade as the home for the transport API and let the
   general-`G` markers stay open, or require the non-abelian (Lie-group-valued)
   extension before any consumer work. This decides whether the Yang-Mills road
   gets parallel transport from this arc or a later one. It is the only thing
   blocking further progress on the item, and it is recorded in the proposal's
   corrected resolution note. Everything below is downstream of it.

2. **`prop-2026-08-13-001` and `-002` (19 carriers)** — authorized under the s837
   widened reading, fully measured, and independent of the grade question above.
   The obvious next executable proof-work item while (1) waits. Re-measure
   member-level before touching anything; the base rate for stale proposals this
   run is 3-for-3.

3. **If (1) comes back "non-abelian first":** the first brick is a Lie-group-valued
   uniqueness statement — Grönwall for `ġ = -A(t)g` where `g` ranges over a matrix
   group rather than a Banach space. Mathlib has the Banach case only
   (`ODE_solution_unique_of_mem_Icc_right`); the matrix-group case can be reduced to
   it by working in the ambient algebra `Matrix n n ℝ` and proving the solution stays
   in the group, which is a genuinely available route and probably the cheapest
   honest entry point. MEDIUM, ~200 lines, key risk is the staying-in-the-group step.

4. **Do not** attempt `horizontalLift_exists_unconditional` at the LTB grade. It is
   stated at general `G` over a bare `PrincipalBundle`; closing it at the abelian
   grade would be proving a different proposition under the old type — the §S5d
   fraud route, one notch generalised.

### Previous predictions

- s837 predicted `prop-2026-08-08-003` Stage 1 would be "the consumer diff, not the
  proof" — **missed**, and the miss was structural rather than an estimate being
  off. See §Difficulty calibration.
- s837 predicted the premises would hold and the item would be executable —
  **half right**: the premises do hold exactly as measured, and the item is
  executable only at a grade the plan did not name.
- s837 predicted "worktree-agent-sized per stage" — **untested**; no agent was
  dispatched, because the session's work turned out to be a measurement and a
  small module rather than a refactor.

### Predictions for next session

- `prop-2026-08-13-001` (17 private carriers): MEDIUM — member-level re-measure,
  then build-then-delete per the s830/s831 idiom. ~120 lines net deletion. Key risk
  is the prose surface, which ran 9 sites per 5 deletions last time.
- Lie-group-valued Grönwall (if (1) returns non-abelian): MEDIUM, ~200 lines, key
  risk is proving the solution stays in the group rather than the ODE itself.

## Open questions

- **Was the abelian restriction a deliberate scoping choice in s799, or an
  unremarked consequence of reaching for Mathlib's Banach ODE stack?** Nothing in
  `HorizontalVelocity.lean` or the s799 journal names it. If it was deliberate,
  there should be a recorded reason and there is not; if it was incidental, then
  the "complete option-(2) replacement surface" language in that module's header —
  which I read three times today without the word "abelian" appearing — is an
  overclaim of exactly the kind this project's honesty machinery exists to catch,
  and it survived because no detector reads *what a theorem quantifies over*.

- **Should there be an instrument for this?** Every honesty detector in the tree
  reads proof bodies, axiom closures, or statement *shapes*. None compares a
  replacement's binders against the thing it claims to replace. The check is one
  command by hand; the question is whether "X is the successor of Y" is a claim the
  repo makes often enough to be worth pinning. It appears in proposals, docstrings
  and journals constantly, and it has now been wrong once in a load-bearing place.

---

## Sorry status changes

No sorry changed status this session. `horizontalLift_exists_unconditional` stays
open and was deliberately not attempted (see §What worked, "Rejected").

New declarations (all sorry-free, all pure kernel, none previously tracked):
`IsSubdivision`, `IsDerivHorizontalLiftOver`, `exists_derivHorizontalLiftOver`,
`derivHorizontalLift_agree`, `derivHorizontalLift_endpoint_eq`,
`parallelTransportAlong`, `parallelTransportAlong_eq_of_lift`,
`parallelTransportAlong_fiber`, `fibreCoordPath_const`,
`isDerivHorizontalLiftOver_const`, `parallelTransportAlong_const`.

Scanner: 7 open, 682 done (+0 this session).

## Session audit (22 dimensions)

**15/22 PASS** | 7 warnings | 0 critical (from the session-838 briefing)

PASS: Audit scan, Vacuous declarations, Axiom contagion, Dependency graph,
Signature drift, Full axiom audit, Proof metrics, Noncomputable audit, Structure
fields, Tautology audit, Instance sorrys, Citation lint, Dashboard YAML, Proof
chain, @[nolint] audit

Warnings carried from the briefing (all pre-existing, none touched this session):
Axiom traces (5 anchors CLEAN), Sorry docs (26/32 documented), @[csimp] scan,
`#lint`, Import hygiene, Environment replay (background), Vacuous axioms.

Manual observations: the two-sided `assert_axiom_cooccurrence_confined` pin in
`PhysProof.lean` is unchanged and still passing at exactly two carriers — nothing
this session touched the axiom pair, which is the intended state given the finding.
The new module's `assert_not_axiom_matching` guards extend the pinned surface: four
new build-gated assertions that the transport API reaches neither ODE axiom.

## Files modified

```
 PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean | 322 +++++++++++++ (new)
 PhysProof.lean                                             |  13 ++++++++++++
```

- `PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean` — new. The
  subdivision-indexed transport API: `IsSubdivision`, `IsDerivHorizontalLiftOver`,
  `exists_derivHorizontalLiftOver`, `derivHorizontalLift_agree`,
  `derivHorizontalLift_endpoint_eq`, `parallelTransportAlong`,
  `parallelTransportAlong_eq_of_lift`, `parallelTransportAlong_fiber`,
  `fibreCoordPath_const`, `isDerivHorizontalLiftOver_const`,
  `parallelTransportAlong_const`. Seven `assert_no_sorry` + seven
  `assert_pure_kernel` + four `assert_not_axiom_matching` pins.
- `PhysProof.lean` — added the module import next to
  `PhysProof.Geometry.FiberBundle.HorizontalVelocity`, and extended the
  whole-project soundness-guard comment above
  `assert_axiom_cooccurrence_confined` with the measured grade finding, so a
  reader of that pin learns why "consumers migrate later" is not the whole story.

Non-Lean: `.proposals.json` (the corrected stage plan appended to
`prop-2026-08-08-003`'s resolution note, Mischa's approval rationale preserved
verbatim above it).

## Activity log highlights

- `strategy | prop-2026-08-08-003` — opened by declaring the re-measurement first:
  10 carriers on the existence axiom, 5 on uniqueness, 2 on both.
- `discovery | prop-2026-08-08-003` — **Stage 1 is not executable as planned**, with
  the six measured differences and the `CommGroup (Multiplicative E)` instance that
  settles the abelian narrowing.
- `milestone | parallelTransportAlong` — the module landed, 7 theorems pure kernel,
  first-try build; `parallelTransportAlong_const` as the genuine counterpart of the
  vacuous `parallelTransport_const_loop`.
- `pattern | stage_plan_grade_check` — the reusable export: a purity measurement is
  not a compatibility measurement, and printing two signatures side by side is the
  check that distinguishes them.
