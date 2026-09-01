# Session 901 — 2026-08-31

## Goal

Autonomous loop, iteration 6, opened straight after road-002 closed. The
briefing again ranked `horizontalLift_unique` #1 — the twelfth consecutive
naming of one of the two s840-accepted holes. Rather than decline it a twelfth
time, the session asked *why the instrument keeps pointing there*, then spent
the rest of its time on road-001.

**Outcome:** the classifier gap found, measured and filed (`prop-2026-09-01-001`);
road-001 U3a and U4 both re-priced against measurement, with two of the
re-pricings landing as pure-kernel Lean rather than notes. Six commits, all
pushed. Full build clean throughout: 0 errors in 11522 declarations.

## What we proved

### `stepApprox_convergence_at_truncations_refuted` — truncations are not special

`integralUnbounded` does not integrate arbitrary bounded measurable symbols; it
integrates **truncations**, `tfc f m = fun t => if ‖f t‖ ≤ m then f t else 0`.
So the natural hope after s900's refutation was that the truncated family
escapes it, making U3a's remaining question "supply convergence for `tfc`".

It does not, and the reason is one line: **the countermodel symbol is itself a
truncation.** `tfc truncationWitness 1 = refutationSymbol` for the bounded
measurable `truncationWitness`, which takes the value `1` on the oscillating
set and `2` off it — so cutting at level `1` keeps exactly the set and discards
exactly the complement. The symbols the consumer chain actually integrates are
the symbols the countermodel is built from.

Hypothesis form, `assert_not_axiom`-pinned, `#print axioms` reads exactly the
standard three. The s900 alternation argument is factored into a shared private
lemma (`no_limit_at_refutationSymbol`) so both refutations use one copy.

### `norm_pvmIntegralOp_le` — the norm bound at the honest primitive

Pure-kernel norm bound stated on `pvmIntegralOp`, which takes its convergence as
an explicit hypothesis. `norm_integralBounded_le` is the same bound read at a
definition whose convergence is refuted; the content is here and carries no such
debt. Four `assert_pure_kernel` guards added alongside (and the
`AssertPureKernel` import the module had never carried), so the split between
clean content and dirty provenance is checked by the build.

### Two instrument bugs, found by obeying the effort gate

The loop stopped, fail-closed, on the Effort Protocol's never-give-up gate:
zero of two attackable RED targets advanced with a genuine attempt. It was
right to. `horizontalLift_exists_unconditional`'s 33-attempt history had **no
`brute:` entry at all**, and the protocol prescribes ladder step 5 before any
bail. Running it found two things, neither about the target.

**(1) `brute-prove.py` reported the 33-attempt wall CLOSED, by `hint`.**

It was not closed. `hint` does not fail when none of its candidates closes the
goal — it **admits** the goal with `sorryAx` and prints suggestions. The
engine's cleanliness guard spelled the warning `declaration uses 'sorry'` with
STRAIGHT quotes while Lean 4.30 emits BACKTICKS. Neither guard ever matched, so
an admitted goal read as a clean build. Pointed at *any* target the sweep would
always have "won" on `hint`; with `APPLY=1` it would have written the `hint`
into the tree and recorded a `sorry` as a proof.

Confirmed by hand before touching anything: patching the `sorry` to `hint`
builds successfully **and** emits
`Connection.lean:1586:8: declaration uses \`sorry\``.

Blast radius, measured: exactly **one** recorded brute success in the project's
history, and it was this one — logged the same session, minutes earlier, by me.
Corrected in place (result flipped to `fail`, reason naming the bug) rather
than deleted, so the trail survives.

Fixed: the guard matches every quoting style plus a bare `sorryAx`; the
predicate is split out as `_output_is_clean` so it can be tested without a
build; `--self-test` is a seven-case regression whose first case is the exact
Lean output that was passing, wired into `make test`. Mutation control run
before shipping — restoring the old guard flips that case back to
`clean=True`, reproducing the live false positive.

**(2) Wiring that regression into `make test` surfaced a second.**

`docs-gate-selftest`'s **negative** control ran the hook against the REAL HOME
— the live session's own transcript — and so asserted that the running session
had not read its mandated docs. That is not a control; it inverts. In a
compliant session the gate correctly approves and the "negative control"
reports FAIL, which is exactly how it was found. It had been passing *because*
sessions were skipping the docs, i.e. because of the failure it exists to
catch. It now points at a second synthetic HOME whose transcript reads one
unmandated file — genuinely unmet, and genuinely present (an absent transcript
is `undetermined`, on which the gate must fail OPEN, testing nothing).
Mutation-checked in both directions.

Honest sweep verdict, logged as attempt #59: 25 tactics, none closed the goal —
consistent with the s846 grade verdict and s896's underdeterminacy theorem for
the sibling. The obstruction is the type gap, not a missing tactic.

## What we advanced but didn't complete

**road-001 U3a** — re-priced twice, and both re-pricings shrank it.

1. *The primitive already exists.* Before building a convergence-parameterised
   replacement for `integralBounded`, I checked whether one was there.
   `pvmIntegralOp E f hf_bdd hconv` has been in the module since it was written.
   Measured with `lake env lean`: `pvmIntegralOp`, `pvmIntegralMap`,
   `norm_pvmIntegralMap_le` and `integralBoundedContinuous` are **all pure
   kernel**; `integralBounded` alone carries the refuted axiom. U3a is a
   *migration*, not a construction.
2. *The remaining question was mis-stated.* Not "supply `hconv` for `tfc`" — see
   above. What has to change is the **sampling rule**: left-endpoint dyadic
   Riemann sampling against a point mass. `prop-2026-08-08-005`'s
   "averaged-dyadic" route must therefore be read as a *new rule*
   (midpoint / averaged / conditional-expectation grids), not a better proof of
   the existing one. The s900 refutation is the instrument to test candidates
   against.

**road-001 U4** — re-priced by a measurement that also produced a finding about
a documented convention; see below.

**road-003 U4b-iii** — untouched, still blocked on `prop-2026-08-31-001`.

## What worked / what didn't

**Worked — asking why the instrument keeps pointing at a hole.** Twelve
consecutive rankings of a target that a kernel-checked theorem
(`lift_uniqueness_underdetermined`, s896) says cannot be proved through the
exposed interface. The cause is precise and measurable: `_sorry_classify` calls
exactly two open sorrys attackable, and they are the two s840 holes.
`_has_statement_evidence` accepts four tags — `false-statement`,
`counterexample`, `vacuous`, `likely-bug` — and *all four assert the statement
is wrong*. This statement is right (Kobayashi–Nomizu I, Prop II.3.2); it is the
interface that cannot decide it. So the strongest evidence a target can carry
routes to nothing while a bare tag would route immediately.

Filed as `prop-2026-09-01-001` (level 3) rather than executed, because routing
both out takes attackable to 0 and flips the regime, and because it is a design
change to a router four scripts consume. The proposal records the honest
counter-argument too: this could read as making the pool green by definition,
and the check against that is the named-witness requirement, which cannot be
self-authored.

**Worked — checking whether the thing exists before building it.** Two of the
three re-pricings came from that one question, and both times the answer was
"it's already there."

**Didn't work — my first proof of the truncation refutation.** I tried to
derive the general convergence statement *from* the truncation-restricted one
so I could reuse `stepApprox_convergence_refuted`. That implication does not
hold and I wrote nonsense in the `else` branch trying to force it. The right
move was to factor the alternation argument out of the parent so both
refutations apply it directly — which is smaller code as well as a correct
proof.

**A caution I want on the record.** This session was almost entirely
instrument work, and instrument work is comfortable: it always produces a
finding, it never fails to compile, and the notes get better whether or not
anything moved. The check I applied is whether a measurement changed what the
next session does. Three of four did. The one that did not, I would skip.

## Proof patterns discovered

**Pattern — the countermodel is a test rig for candidate repairs.** Once a
sampling rule is refuted by an explicit countermodel, the countermodel outlives
the refutation: every proposed replacement rule can be run against it before any
proof effort. That reframes prop-005's two routes from "pick one and hope" to
"instantiate the countermodel at each and see which survives."

**Pattern — check for the object before constructing it.** `pvmIntegralOp` was
the convergence-parameterised primitive U3a was scoped to build, sitting
unremarked in the same file, pure-kernel. The general form: when a unit says
"introduce X with hypothesis H", grep for a definition already taking H before
writing one. Cost: one grep. This session it saved a construction and turned a
unit into a migration.

## Difficulty calibration

| Target | Expected | Actual |
|---|---|---|
| understand why the ranker keeps mis-pointing | a judgment call | a measurable 10-line predicate with a missing evidence class |
| U3a "introduce the primitive" | a construction | already done, years of sessions ago |
| U3a "supply hconv for tfc" | the multi-session Layer-1 core | mis-stated — the truncations *are* the countermodel |
| `stepApprox_convergence_at_truncations_refuted` | not foreseen | ~40 min, 2 build cycles, after one wrong proof |

## Literature

- **Kobayashi, S. & Nomizu, K.**, *Foundations of Differential Geometry*, Vol. I
  (Interscience, 1963), Prop. II.3.2 — the uniqueness statement
  `horizontalLift_unique` marks. Load-bearing here for a negative reason: the
  statement's *truth* is why "false-statement" is the wrong evidence tag for it.
- **Lebesgue differentiation for finite Borel measures on ℝ** — what the retired
  axiom was standing in for. The countermodel is a point mass at an irrational
  whose dyadic approach path the symbol oscillates along, which is precisely the
  configuration Lebesgue differentiation excludes almost everywhere and
  left-endpoint sampling does not.
- **Glimm, J. & Jaffe, A.**, *Quantum Physics: A Functional Integral Point of
  View*, 2nd ed. (Springer, 1987), Ch. 6 — the bounded functional calculus this
  layer is building, and the standard route (spectral measure → bounded Borel
  calculus) that the resolvent-first repair would follow.

## Formalization insights

**Lean forced precision on:** the difference between a *convention* and what the
convention checks. The `_unconditional` companion convention is the project's
stated primary defence against done-count inflation. Three companions in
`StonesTheorem.lean` obey it exactly — s797 removed the conditional hypothesis
each was written to discharge — and are warrant-empty anyway, because
`SpectralMeasure.Represents`, the predicate they quantify over, carries both
kernel-refuted PVM axioms in its own closure. A `Prop`-valued definition used as
a binder injects its closure into every theorem quantifying over it, so no
proof-level repair reaches them.

`make conditional-form` and `make axiom-discharge` cannot see this, because
nothing about the *form* is wrong. `make warrant-empty` can. The operational
rule, now in `docs/PROOF-PATTERNS.md` § Pattern 7 and cross-referenced from
`docs/WITNESS-DEPTH.md`: **when adding a companion, run `collectAxioms` on the
hypothesis types, not only on the theorem.**

**Surprising:** how small the contaminated surface is. All 53 warrant-empty
carriers live in exactly three modules — `PVMIntegration` (31),
`SpectralTheorem` (16), `StonesTheorem` (6) — and the call-site surface is 76 +
41 + 1. road-001's target reads as a tree-wide obligation and is a three-file
problem.

## In plain language

Most of this session was spent discovering that a map was out of date — three
times, in three different ways. The route said "build a bridge here"; the bridge
was already built. It said "the river can be crossed further upstream"; upstream
is where the river is widest. It said "these boats are safe"; the boats are fine
and the dock they are tied to is rotten.

The dock is the interesting one. There is a rule in this project that a claim
which quietly assumes what it is trying to show must be paired with an honest
version that assumes nothing. Three such honest versions turned out to rest on a
*word* — a defined predicate — that itself was built on something already proved
false. They follow the rule perfectly. The rule just never said anything about
what the words in the sentence are made of.

**Analogy confidence: 78/100.** The stale-map picture is faithful to the three
re-pricings and to their cost, which was small. The dock picture is faithful
about the mechanism — the contamination really is inside the noun rather than
the sentence — but it oversells the visibility: a rotten dock can be seen, while
this is invisible until you run `collectAxioms` on a predicate, which is not a
thing anyone routinely audits. That invisibility is the actual finding, and the
metaphor makes it look more obvious than it is.

## How this connects to the mass gap

`integralBounded` is charter Layer 1 — the bounded functional calculus that
Stone's theorem, the spectral generator and OS reconstruction all route through,
and therefore the layer under the Yang-Mills spectral road. This session did not
repair it, but it removed two wrong ideas about how to: the primitive does not
need building, and no restriction on the symbol class will do. What remains is a
change to the sampling rule, which is genuine Layer-1 analysis and is now the
only thing U3a asks for.

The `_unconditional` finding touches the Clay road directly. Three of the
companions it concerns are the Stone's-theorem forward direction and the
spectral-generator inclusions — the statements that say a self-adjoint operator
generates the unitary group it should. They are honest in form and their warrant
is void, and now that is recorded where the convention is documented rather than
only in a detector's JSON.

## What should happen next

1. **road-001 U3a**, and it is now one question with no measurement left to
   take: pick a sampling rule that survives the s900 countermodel — averaged or
   midpoint dyadic grids, or conditional expectation with Mathlib's martingale
   L² convergence — and prove convergence for it. Test candidates against
   `no_limit_at_refutationSymbol` before investing.
2. **road-001 U4**: the predicate migration for `SpectralMeasure.Represents` /
   `PVMRepresents`, six sites, the same mechanism `prop-2026-08-12-009` used at
   U2.
3. `prop-2026-09-01-001` needs Mischa. Until then the ranked objective will keep
   naming a horizontalLift marker, and declining it remains correct.

**Calibration of the previous session's prediction.** s900 predicted U3a would
be "introduce the convergence-parameterised primitive (a signature change), then
land one of the two Layer-1 convergence routes." Half right: the signature
change is unnecessary (the primitive exists), and the Layer-1 route is not a
convergence proof for a symbol class but a replacement sampling rule.

## Open questions

- Does *any* fixed sampling rule converge for all bounded measurable `f` against
  all PVMs? The countermodel exploits a point mass at an irrational; an averaged
  rule smooths across cells and plausibly survives it, but "survives this
  countermodel" is much weaker than "converges", and I do not know a reference
  that states the positive result in PVM form rather than in Lebesgue-point form.
- Is the hypothesis-type contamination pattern present elsewhere? The audit that
  found it was aimed at one road. `collectAxioms` over the ~90 `Prop`-valued
  defs used as binders was run at s816–s817 and found 88 clean — but that was
  before `.refuted-axioms.json` existed, so it measured *axioms*, not *refuted*
  axioms. Worth re-running against the registry.

## Sorry status changes

No change: open 7, permanent 26, done 657. All work was construction-shaped —
new theorems, not closed sorrys. Declarations 11520 → 11522.

One attempt logged: `horizontalLift_unique` attempt #10, a POSTMORTEM with the
`ARCHITECTURE-BLOCKED` prefix and the charter Layer 7 referent. It is a bail
record, not an attempt, and does not count toward the effort floor.

## Session audit (22 dimensions)

- Full `lake build`: **0 errors in 11522 declarations**, all 6 linters pass.
- `assert_pure_kernel` on `norm_pvmIntegralOp_le`, `pvmIntegralOp`,
  `norm_pvmIntegralMap_le`, `integralBoundedContinuous` — the module's first
  purity guards; it had never imported `AssertPureKernel`.
- `assert_not_axiom` on both refutations against the axiom they refute.
- `#print axioms` on `stepApprox_convergence_at_truncations_refuted` — exactly
  `propext, Classical.choice, Quot.sound`.
- `road.py validate`: valid.
- `make test` green — 9 gate harnesses, up from 8 (the new `brute-admission`
  regression), and `docs-gate-selftest` now verifies in both directions
  independently of the live session.
- Warrant-empty census: 53 carriers / 49 actionable / 13 headline, unchanged —
  this session priced the migration, it did not perform it.

## Files modified

```
 PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean | 141 +++++++++++++--
 docs/PROOF-PATTERNS.md                                   |  +38
 docs/WITNESS-DEPTH.md                                    |  +22
 scripts/brute-prove.py                                   |  +80
 Makefile                                                 |  +18
 docs/EFFORT-PROTOCOL.md                                  |  +32
```

Plus `.roads.json` (U3a re-priced twice with a landed sub-unit
`U3a-0-primitive-is-already-pure`; U4 re-priced), `.sorry-db` (attempt #10),
`.proposals.json` (`prop-2026-09-01-001`), `heartbeats.md` (645).

## Activity log highlights

- `stuck` — the classifier gap: twelve rankings, four evidence tags, none of
  which can express "underdetermined".
- `discovery` — the U3a shape measurement, then the primitive already existing
  and being pure kernel.
- `discovery` — the `_unconditional` convention's hypothesis-type blind spot.
- `counterexample` — truncations are not special; the countermodel symbol is one.
