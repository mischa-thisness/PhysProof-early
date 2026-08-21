# Session 864 — 2026-08-20 (the clause was free, and so was the disclaimer)

## Goal

s858 packaged the three rest-transport laws into `restTransportSubgroup :
Subgroup (unitary 𝔸)` and left one question it could not answer from inside:
does the `RestsAtEnds` clause in `IsRestTransport` make that a *proper*
subgroup of the physical transports? The clause is not physics. It was
introduced in s854 so that concatenation could glue two lifts without a seam
condition, and it has been carried as an admission price ever since.

s863 built the missing analysis — `exists_reparam_into_restingCoeffs`, every
connection can be put at rest without changing its transport — but stopped
short of feeding it back into the predicate. This session does that, and then
keeps going: with the clause retired, the question "how big is this group?"
becomes answerable from both sides.

## What we proved

**The clause is free.** `IsTransport` is `IsRestTransport` minus `0 < ε` and
`RestsAtEnds A T ε` — the predicate a physicist would write — and
`isRestTransport_iff_isTransport` says the two agree. Take `ε := T/4` (so
`2ε < T`, the condition s862 proved necessary and s863 proved sufficient) and
reparametrise by the rest schedule. Four things transfer:

| clause | why it survives |
|---|---|
| at rest | `reparam_mem_restingCoeffs`: `dφ • (A ∘ φ)` vanishes wherever `dφ` does |
| anti-Hermitian | `star` is trivial on the real scalar `dφ t`; `smul_neg` closes it |
| bounded | `φ` maps `[0,T]` into itself, and the *schedule's speed* is bounded |
| endpoints | `φ 0 = 0`, `φ T = T`, so only the clock changed |

The third needed a new brick. `IsRestTransport` asks for a norm bound, and
`dφ • (A ∘ φ)` inherits only half of one for free. `restScheduleDeriv` is
continuous (`deriv Real.smoothTransition` is, by `ContDiff.continuous_deriv`),
`[0,T]` is compact, and `IsCompact.exists_bound_of_continuousOn` supplies a
constant without naming it. No sharp constant is claimed; none is needed.

Consequence: `restTransportSubgroup` is not a subgroup of the transports. It
**is** the transport group (`mem_restTransportSubgroup_iff_isTransport`).

**The group is large (lower bound).** `isTransport_exp`: every `exp a` with
`a` skew-adjoint is a transport, witnessed by the *constant* connection
`A ≡ -a` and its one-parameter lift `t ↦ exp(t a)`. Mathlib's
`hasDerivAt_exp_smul_const'` gives the derivative; `star_neg` gives
admissibility. This is the only infinitesimal-to-global direction available on
an interval — nothing here computes a curvature — so it is the trivial half of
Ambrose–Singer, labelled as such in the docstring rather than dressed up.

**The group is small (upper bound).** `transport_joinedIn_unitary`: a
transport is not merely unitary, it is `JoinedIn (unitary 𝔸) 1 u`. The reason
was in the data from the start and had never been said — a lift is
differentiable, hence continuous, and unitary at every time by the s848
conservation law, so **the lift is the path**. Reparametrising `[0,T]` onto
Mathlib's `I` is the only work. Subtype form:
`restTransportSubgroup_le_pathComponent`, which in an algebra with
disconnected unitary group excludes every component but one.

**The abelian case closes exactly.** `restTransportSubgroup_complex_eq_top`:
over `ℂ` every unitary is a transport, because `‖u‖ = 1` gives
`u = exp(i·arg u)` (`Complex.norm_mul_exp_arg_mul_I`) and `i·arg u` is
skew-adjoint. The first transport group in this development that is
*determined* rather than sandwiched — the `U(1)` holonomy group is all of
`U(1)`, computed. And `restTransportSubgroup_complex_ne_bot` rules out
`⊤ = ⊥` in disguise.

**The duration is free too.** `IsTransportOn T u` is `IsTransport` with the
window supplied rather than quantified, and `isTransportOn_rescale` re-times by
the linear `φ s = (T/S)·s`: the coefficient picks up the constant factor `T/S`
and nothing else changes. So the transport group does not depend on the window
length and `T = 1` is canonical
(`isTransport_iff_isTransportOn_one`). Third normalisation shown free this
session.

That needed `matrixLift_reparam_cross`, the two-window chain rule — which
turned out to be the same-window one all along. `HasDerivWithinAt.scomp` takes
a `MapsTo` between two sets; nothing in the argument ever compared the two
endpoints. `matrixLift_reparam` is now one line on top of it rather than a
second copy of the proof.

**The lower bound is a group, not a set.** `exp_mem_restTransportSubgroup`
places each exponential inside; `closure_expSkew_le_restTransportSubgroup`
places the whole subgroup they *generate* inside, via `Subgroup.closure_le`.
The exponential image is not closed under multiplication in a noncommutative
algebra, so the set-level statement leaves the reader to take the closure
themselves — and that is where an inclusion quietly stops being the statement
you wanted.

## What we advanced but didn't complete

**Ambrose–Singer** is still unbuilt, and this session made the gap *sharper*
rather than smaller. The sandwich now reads: `exp(skew) ⊆ transports ⊆
pathComponent 1`. Closing it in general is exactly the question of which
unitaries a *path-ordered* exponential reaches, and that is a statement about
products of exponentials, not about any single one. Nothing here touches
curvature, because the connections in this file live on an interval, where
curvature is not defined. A two-parameter family — a connection on a square,
and the holonomy of a small rectangle — is the next real object.

**The bundle grade** did not move. Everything this session proves lives at the
algebra grade (`𝔸` a normed star-algebra); `exists_bundle_horizontalLift_unitary`
and the `P → M` machinery in `UnitaryBundleLift`'s `Bundle` section should
inherit the path statement and the duration normalisation verbatim — nothing in
either argument is algebra-specific — but that lift was not made.

## What worked / what didn't

**Worked: reading the failure of my own detector instead of the file.** The
s859 unrealized-clause detector shipped with one known false positive,
`C0Semigroup`, which s859 left unsuppressed on purpose, with a paragraph about
why suppressing a finding in a file you have no other business in is how a
reading list becomes a list of things you already agreed with. That paragraph
was right and the diagnosis under it was wrong. The clause is not "unrealized
by design". It is *realized* — by `map_add`, in an equation,
`T(s+t) = (T s).comp (T t)` — and the only content word the clause has is
`semigroup`, the structure's own name. So the defect was never in the file. It
was in my rule.

Bug 6, then: a clause whose discriminating vocabulary is entirely the
structure's own name is naming the structure, not promising a field. Such
clauses now join pure-symbol ones as **unjudgeable** (`clauses_selfnamed`).
5 findings → 4, all four read as genuine.

**Worked: the mutation control, which caught me being satisfied too early.**
After adding the rule I ran `--self-test` and it passed. That meant nothing —
it passed before the change too. Only planting the mutation (replace the
guard with `False`) and watching the fixture fail with *exactly the live false
positive* made it a test of the rule. This is the s861 standard applied to a
rule written twenty minutes earlier.

**Worked: two independent routes to the same element.** `HasDerivAt.cexp`
differentiates `Complex.exp` of an affine function; `hasDerivAt_exp_smul_const'`
differentiates `NormedSpace.exp` of a scalar multiple. `exp_neg_I_agrees` ties
them via `Complex.exp_eq_exp_ℂ`. If either construction were wrong the tie
would fail to typecheck. Agreement between two derivations is evidence; one
derivation run twice is not.

**Didn't work first time: metavariable ordering.** `refine isTransport_endpoint
(C := 1) one_pos _ _ (by norm_num) _` elaborated the `g 0 = 1` goal before `g`
was determined, leaving `?m.43 0 = 1`. Naming `(A := …) (g := …)` explicitly
fixed it. Cost: one build cycle.

**Didn't work first time: `unitInterval.coe_zero` does not exist** under that
name. `simp` discharges the coercion without it.

**Didn't work at all, and I did not notice for two hours: my own spot-check of
the conditional-form report.** I ran the detector, then queried its JSON with
`d.get('findings', d.get('theorems', []))` and printed "hits in my files: 0".
The real key is `conditional_form`. The query read an empty list and the zero
looked like a clean result. There *was* a hit the whole time —
`isTransport_endpoint`, whose body projects nine of its ten binders into an
existential.

The hit turns out to be the legitimate case (`IsTransport` is a `def`, and
this is its constructor; `counted_as_done: false`, so no public number moved),
and it is now disclosed in the docstring so the next reader of the report does
not have to re-derive that judgement. But the check that told me it was fine
was blind, not right, and the detector's own stdout would have shown it. Same
family as the s789 "guards green because blind" finding, except the blind
guard here was a throwaway script I wrote thirty seconds earlier.

## Proof patterns discovered

- **A normalisation cannot price itself** — a definition carrying a baked-in clause cannot tell you what the clause cost, because every statement about it quantifies over data that already satisfies it.
- **Free is not idle** — a theorem that deletes a hypothesis must exhibit data that violated it, or "the hypothesis was never binding" is an equally good reading of the same result.
- **Bound a group from both sides before naming it** — `exp(skew) ⊆ G ⊆ pathComponent 1` turns "is `G` everything?" into two questions with known shapes, where either half alone turns it into nothing.
- **The mutation is the test, not the pass** — a fixture that stays green when you delete the code it certifies is measuring the fixture, not the code; plant the bug and watch it fire.
- **Two derivations beat one derivation twice** — independent Mathlib routes to the same object are evidence; a corollary of the thing you are checking is not.
- **A zero from an unvalidated query is not evidence of absence** — print a report's JSON keys before filtering it, or prefer the tool's own stdout; a guessed key returns `[]` and reads exactly like clean.

**A normalisation cannot price itself.** When a clause is baked into a
definition, the definition cannot tell you what the clause cost — every
statement about the predicate quantifies over data that already satisfies it.
To find out, you have to build the map that *undoes* the normalisation and
show it lands back inside. That is what `exists_reparam_into_restingCoeffs`
is for, and it is the same shape as the mutation control: neutralise the
thing, see whether anything changes.

**Free is not idle.** A theorem that deletes a hypothesis invites the reading
"the hypothesis was never binding". `restIsFree_separation` refutes that over
`ℂ`: `A ≡ i` is admissible, rests at *neither* end for any `ε > 0` (it is
nowhere zero), and its transport `exp(-i)` has imaginary part `-sin 1`, so it
is not `1`. The theorem is applied to data that genuinely violates the clause
it establishes, and returns a genuinely non-identity element.

**Bound from both sides before claiming a group.** `exp(skew) ⊆ G ⊆
pathComponent 1` is a more useful statement than either half, because it makes
"is `G` everything?" a question with a shape: it asks whether the unitary
group is connected and whether `exp` is onto. Over `ℂ` both hold and the
sandwich collapses; the docstring says explicitly that it does not generalise,
and cites `C(S¹)` as the standard counterexample rather than proving it.

## Difficulty calibration

- `isRestTransport_of_isTransport`: rated MEDIUM, actual MEDIUM — four clauses to transfer and one build cycle lost to elaboration order, not mathematics.
- `exists_restScheduleDeriv_nnbound`: rated EASY, actual EASY — the only judgement in it was declining to compute a constant that nothing downstream needs.
- `isTransport_exp`: rated MEDIUM, actual EASY — landed first try; Mathlib's `hasDerivAt_exp_smul_const'` is a better fit than I had assumed it would be.
- `transport_joinedIn_unitary`: rated MEDIUM, actual MEDIUM — the `Path` plumbing and the `unitInterval` coercions cost more than the mathematics did.
- `restTransportSubgroup_complex_eq_top`: rated MEDIUM, actual EASY — `Complex.norm_mul_exp_arg_mul_I` did the whole job, first try, no search.
- `isTransportOn_rescale`: rated MEDIUM, actual EASY — once `matrixLift_reparam_cross` existed the whole proof was four `show`s and a `calc`.

Four of five bricks compiled on the first attempt. The systematic bias this
session was **over**-estimating: I priced Mathlib's exponential and argument
APIs as gaps to be worked around, and both were already exactly the right
shape. The one real cost was Lean elaboration order, which no difficulty
rating anticipates.

## Literature

- **Kobayashi & Nomizu, *Foundations of Differential Geometry* I, §II.4** —
  the holonomy group of a connection, and the standard reduction to loops
  reparametrised to start and stop at rest. The reduction is stated there as
  a convenience; `isRestTransport_iff_isTransport` is the statement that it
  costs nothing, which K&N assume without comment.
- **Ambrose & Singer (1953), "A theorem on holonomy", *Trans. AMS* 75** — the
  destination. Requires curvature, hence at least a two-parameter family;
  nothing in this arc has one.
- **Pedersen, *C\*-Algebras and their Automorphism Groups*, 1.4.10** — the
  exponentials of skew-adjoint elements generate the identity component of
  the unitary group. Cited in the docstring as a citation, and explicitly
  *not* used: `restTransportSubgroup_complex_eq_top` is proved for `ℂ` by the
  `arg` computation, not by appeal to this.
- **`C(S¹)`** — the standard algebra whose unitary group is disconnected: the
  identity function has winding number 1 and no exponential reaches it. This
  is why the `ℂ` determination is stated for `ℂ` and not in general.

## Formalization insights

**`omit` is load-bearing in surprising places.** Three lemmas in
`MatrixHorizontalLift` mention no `𝔸` at all and still needed
`omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in` — and once
omitted, `(𝔸 := 𝔸)` becomes an *error*, not a no-op. The first build failed on
exactly that. The rule that emerges: if you `omit` the instances, the type
variable is gone from the signature too, so downstream applications must not
name it.

**`ℝ≥0` at the boundary, not in the middle.** `IsCompact.exists_bound_of_continuousOn`
returns a real bound; `IsRestTransport` wants `ℝ≥0`. Paying the
`Real.toNNReal` coercion once, inside `exists_restScheduleDeriv_nnbound`, kept
every downstream proof free of sign bookkeeping — `nnnorm_smul_le` and
`mul_le_mul'` then compose with no side conditions at all.

**Proof terms in statements are the file's own idiom.**
`transport_mem_restTransportSubgroup`'s conclusion embeds
`restTransport_mem_unitary (…)` in a subtype. That reads suspicious in
isolation, but it is exactly the shape of s858's `restTransport_mem_subgroup`,
and the content is proof-irrelevant plumbing: the membership unfolds to
`IsRestTransport (g T)`. Following the file's idiom beat inventing a cleaner
one that took a derivable hypothesis.

## In plain language

Imagine being told that the only journeys that count are the ones where you
coast for the first few seconds and the last few. That sounds like a rule
about which destinations you can reach. It is not: take any journey at all and
re-time it — start slow, end slow, same road, same finish. You arrive in
exactly the same place.

What this session proves is that the re-timing always exists. So the coasting
rule never removed a single reachable destination, and the set of places you
can get to by "steering carefully the whole way" is exactly the set you get
with the rule in force.

Where the analogy breaks: re-timing genuinely changes the *steering rule you
feel* — the coefficient gets multiplied by your speed — so the two journeys
are not the same journey. Only the endpoint is the same. (Confidence: 88. The
metaphor gets the free-ness and the endpoint-preservation right; it hides that
"speed" here is a scalar acting on a matrix-valued field, and it says nothing
about why the *anti-Hermitian* condition survives, which is the part that
makes the destination stay unitary.)

And then two more things, once the rule is out of the way. Every "steady
rotation" — turn at a constant rate forever — is one of these journeys, so the
set of destinations is at least that big. And every journey is a continuous
walk that never leaves the space of legal destinations, so the set is at most
one connected piece of it. Over the simplest case — rotations of a circle —
those two bounds meet, and the answer is: every rotation. All of them.

## How this connects to the mass gap

The Yang–Mills construction charter files parallel transport and holonomy
under Layer 7. Two things this session changes about that road.

First, `restTransportSubgroup` can now be *called* the transport group without
a qualifier. Before today, every statement about it carried an unpriced
normalisation, and a reader was entitled to ask whether the group being
studied was the physical one. That question is closed.

Second — and this is the part that matters for the gap — the sandwich
`exp(skew) ⊆ G ⊆ pathComponent 1` is the first structural constraint on
holonomy in this development that is not simply "it is unitary". For
`SU(N)`-valued connections the upper bound is not restrictive (`SU(N)` is
connected), but the *shape* of the argument is what transfers: the lift's own
continuity, which nobody had used, is a constraint on where it can end.

What remains, and remains large: curvature. Ambrose–Singer says the holonomy
algebra is generated by the curvature transported around; there is no
curvature on an interval. The honest statement of where this arc stands is
that the analysis side of the holonomy group is now complete at the
one-parameter grade, and the two-parameter grade has not been started.

## What should happen next

1. **A connection on a square, and the holonomy of a rectangle.** This is the
   first object in the arc that has a curvature. `matrixLift_concat` and
   `matrixLift_reverse` already compose the four sides; what is missing is the
   two-parameter family and the `O(ε²)` expansion. This is the real next step
   and it is not small.
2. **Is the exponential lower bound tight?** `closure_expSkew ≤ G ≤
   pathComponent 1` are now both groups. For a C\*-algebra the classical
   statement is that the two coincide; proving it here means showing every
   transport is a *finite product* of exponentials, which is a statement about
   subdividing the window and is not obviously out of reach.
3. **`transport_joinedIn_unitary` at the bundle grade.** The
   `exists_bundle_horizontalLift_unitary` machinery should inherit the path
   statement; nothing about the argument is algebra-specific.

## Open questions

- Is the upper bound tight? `pathComponent 1` in `unitary 𝔸` is the set of
  unitaries reachable by *some* continuous path; a transport is reachable by a
  path that also solves an ODE with bounded anti-Hermitian coefficient. Whether
  every continuous path can be so re-fitted is not obvious and is not proved
  here.
- The `ℂ` determination used `arg`, which is a choice of branch. Does an
  argument exist that does not, and would it generalise to `𝔸` with connected
  unitary group?
- How many other "known limitations" in this repository are rule bugs wearing
  a disclaimer? The `C0Semigroup` false positive survived a session that was
  *specifically about* reading every hit against source, because the
  disclaimer read as the same kind of honesty as the fix.

## Sorry status changes

None. Open 8 (7 + 1 orphaned), permanent 26, done 677. Thirty-two sorry-free
declarations added, all `assert_no_sorry` and `assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean, six build-gated linters green.
- Every new declaration carries both guards; no `sorry`, no project axiom, no
  `native_decide` anywhere in the new closure.
- One new Mathlib import (`Topology.Connected.PathConnected`).
- Honest-count detectors: `detect-conditional-form` reports **one** hit in the
  touched files — `isTransport_endpoint`, the introduction rule for a `def`,
  now `[self-annotated]` and `counted_as_done: false`, so the gate's
  `undisclosed` count stays at 0. `detect-unrealized-clause` 5 → 4 findings,
  the removed one demonstrated a false positive against source.
- Translation fidelity: `IsTransport` is Kobayashi–Nomizu's parallel-transport
  endpoint without their unstated reparametrisation convenience; the
  convenience is now a theorem rather than a convention.
- Non-degeneracy is proved, not asserted, at three separate points:
  `constI_not_restsAtEnds` (the clause was binding on the data),
  `exp_neg_I_ne_one` (the output is not the identity), and
  `restTransportSubgroup_complex_ne_bot` (`⊤` is not `⊥`).

## Files modified

```
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean |  95 ++++
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean    | 530 +++++++++++++++
 scripts/detect-unrealized-clause.py                      |  80 ++-
 docs/RIGOR-DETECTORS.md                                  |  18 +-
```

## Activity log highlights

- `strategy isRestTransport_of_isTransport` — is the rest clause a real price?
- `proved isRestTransport_iff_isTransport` — it is not; the two predicates agree
- `proved isTransport_exp` — the exponential image is inside the group
- `proved transport_joinedIn_unitary` — the lift is the path (upper bound)
- `proved restTransportSubgroup_complex_eq_top` — first determined transport group
- `counterexample detect-unrealized-clause` — the false positive was a rule bug
- `proved isTransport_iff_isTransportOn_one` — the duration is a normalisation too
- `pattern mutation-control` — a passing self-test that would pass anyway is not a test
