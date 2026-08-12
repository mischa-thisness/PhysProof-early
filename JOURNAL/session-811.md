# Session 811 — 2026-08-12

## Goal

Three items, all inherited: `pexp-807-01` came due exactly this session; s810
left a boundary written into its own docstring (§14c needs an injective atom
enumeration, so `diagPVM` with repeated eigenvalues is not covered); and
heartbeat 535's historical-dependency sweep had been carried unrun for three
sessions.

**Outcome:** all three. The metric's falsifier fired and split the verdict; the
boundary turned out not to exist; and the sweep found a real population and
immediately refined the hypothesis that motivated it. 0 sorrys closed — none
targeted.

## What we proved

**The injectivity hypothesis is gone, not weakened** (§14d,
`proj_congr_of_atomic_of_range`, commit `3cbfcad15`).

s810's §14c required the atoms enumerated injectively. `diagPVM b lam` need not
oblige — a diagonal operator may repeat an eigenvalue — and s810's journal
recorded the repair as "a dedup step, easy, not landed". It is not a dedup step.
`disjointed` turns **any** enumeration into a pairwise-disjoint family whose
`k`-th member sits inside `{ts k}`; a subset of a singleton is `∅` or the
singleton; and §14b covers both. The injectivity was doing nothing except
making the family disjoint by hand.

So: dyadic twins agree on **every** subset of `ℝ` as soon as one of them has
atoms whose range exhausts the space, with no condition on the enumeration at
all. Closure `[propext, Classical.choice, Quot.sound]`, `assert_pure_kernel`
pinned. §14c is kept — same statement, stronger hypothesis, and its proof is
what made the general form visible — with its header repointed at §14d instead
of naming an open boundary.

The four-session arc now reads, with no remaining gap on the atomic side:

| | claim |
|---|---|
| s809 §14 | `PVMRepresentsC` cannot see off a countable dyadic grid |
| s810 §14b | dyadic twins agree on every singleton — unconditional |
| s810 §14c | atomic ⟹ agreement everywhere (injective enumeration) |
| s811 §14d | …and the injectivity is unnecessary |

## What we advanced but didn't complete

- **The historical-dependency sweep found a population, not a verdict.**
  35 call sites, 2 audited. The remaining 33 are logged as `pexp-811-01` with
  an explicit falsifier, and the log says in terms that only 2 of 35 were
  audited. That is a candidate population, not a finding, and it should not be
  cited as one.
- **The non-atomic side is untouched and stays that way.** §14b is vacuous
  there; combined with s733 the object whose uniqueness is at issue may not
  exist. No work is planned; the honest position is that the question is
  set-theoretic.

## What worked / what didn't

**Worked — asking whether the hypothesis is load-bearing before doing the work
it seems to demand.** s810 named a repair ("enumerate the distinct
eigenvalues") and priced it. The right move was not to do that but to ask what
the injectivity was *for*. It was for disjointness, and `disjointed` supplies
disjointness from nothing. The named repair would have worked and would have
left a worse theorem.

**Worked — the sweep's own audit step, which contradicted its headline.** The
grep found 35 sites and the temptation was to report 35. Reading two found one
that is a *deliberate, disclosed* bridge — its docstring already says "the
statement's subject carries the Mathlib-debt axiom", and its proof already
routes through the continuous lemma. Counting it as a defect would have been
the `pexp-803-02` error again: counting vocabulary instead of instances.

**Didn't work — nothing failed this session**, which is itself worth noting
after two sessions that each opened with a self-inflicted break. The difference
is that both mathematical changes were leaf-file changes with a full build run
before the commit was trusted.

## Proof patterns discovered

**Ask what a hypothesis is *for* before satisfying it.** A hypothesis in your
own theorem is a claim about what the proof needs, and it is a claim you wrote
while the proof was still forming. `proj_congr_of_atomic` asked for injectivity
because the first proof built the disjoint family by hand. The second proof
does not need it. When a hypothesis blocks an application, the first question
is not "how do I establish it" but "which step consumed it".

**Routing-in-a-statement is a different defect from routing-in-a-proof, and it
is worse.** Nelson (s808) was convenience routing inside a proof: invisible,
and removable without touching any statement. What the sweep finds here is
convenience routing inside a *statement* — theorems whose subject *is*
`integralBounded`, so the refuted axiom is in what they claim, not in how they
claim it. A proof can be re-routed silently; a statement cannot be re-routed
without changing what it says, so the repair is a migration and not a cleanup.
Separate the two before counting either.

## Difficulty calibration

s810 priced the dedup step as "short" and it was, but for the wrong reason: not
because enumerating distinct eigenvalues is easy, but because it was
unnecessary. Second consecutive session where the estimate was right on cost
and wrong on mechanism. The pattern in both: I price the work I have imagined,
and the actual work is a different shape at a similar size.

## Literature

- N. Dunford & J. Schwartz, *Linear Operators III*, XVIII.2 — atomic spectral
  measures; the sum-over-atoms representation §14d generalizes to arbitrary
  (non-injective) enumerations.
- P. Halmos, *Introduction to Hilbert Space and the Theory of Spectral
  Multiplicity* (1951), §§36–39 — spectral multiplicity is exactly what a
  repeated eigenvalue expresses, and exactly what §14d no longer needs to
  exclude.
- Mathlib `Mathlib/Order/Disjointed.lean` — `disjointed`, `disjoint_disjointed`,
  `iUnion_disjointed`, `partialSups_disjointed`. Root namespace in this rev.

## Formalization insights

**What Lean forced precision on.** "Atomic" hides a multiplicity assumption
that physics never states, because physics writes the spectrum as a *set* and
Lean makes you write it as a *function*. The injectivity hypothesis was the
shadow of that choice, not of the mathematics. `disjointed` is the general
answer: it converts an arbitrary indexing into a disjoint one without
mentioning the index at all.

**What was surprising.** That the same Mathlib lemma (`disjointed`) solved both
the continuity-from-below construction in s810 and the multiplicity problem
here. Twice in two sessions, "make an arbitrary family disjoint" was the whole
of the difficulty.

## In plain language

Yesterday's theorem said: two spectral measures that agree on a countable grid
must agree everywhere, provided the observable's readings form a ladder of
*distinct* levels. Today's removes the word distinct. Quantum systems routinely
have several independent states at the same energy — that is degeneracy, and it
is physically ordinary — so a theorem that excluded it would have missed most
of the cases anyone cares about.

The fix was not to work around repeated levels but to notice that the proof had
never needed them separated. There is a standard construction that takes any
list, possibly with repeats, and trims each entry to the part not already
covered by the earlier ones. Feed the list of energy levels through it and the
repeats become empty entries, which contribute nothing and are agreed upon
trivially.

Analogy confidence: 90/100
Breaks down where: "trims each entry" suggests an operation on the levels
themselves; it acts on the *sets* attached to them, and the reason empty entries
are harmless is that both measures assign the empty set the zero projection —
a fact about measures, not about trimming.

## How this connects to the mass gap

Degeneracy is not a corner case on this road — it is the generic situation for
a Hamiltonian with symmetry, and the Yang–Mills Hamiltonian has a great deal of
symmetry. A uniqueness result for spectral measures that assumed simple
spectrum would have been unusable at exactly the instances the Clay road cares
about. §14d removes that restriction for the atomic case.

Nothing here moves a mass-gap sorry. What it does is finish making the legacy
grade's residue measured rather than open-ended, which is what s809 started.

## What should happen next

1. **Audit the remaining 33 sites** (`pexp-811-01`, recheck ~s815). The
   question is how many are deliberate disclosed bridges versus statements with
   no content requiring the measurable route. If most are bridges, the sweep
   found a documentation artefact and should say so.
2. **`pexp-809-01` recheck (~s813)**, **`pexp-810-01` recheck (~s814)**.
3. **The non-atomic question stays open by choice**, not by neglect: is there a
   PVM that exists, has a non-atomic part, and admits a dyadic twin?
4. **For Mischa:** `prop-2026-08-08-006` then `-005` — and `-005` now has a
   second argument behind it, since the 35-site population is exactly the
   migration it proposes. Then `-003`, `-001`, `-002`,
   `prop-2026-08-12-004`, `-005`, and the Cloudflare Workers token.

## Open questions

- Two sessions running, the estimate was right on size and wrong on mechanism.
  Is that a pricing skill worth having (the size is what schedules the work) or
  a diagnostic failure (the mechanism is what tells you whether to start)?
- `disjointed` solved two unrelated-looking problems in two sessions. Is
  "make an arbitrary family disjoint" a recurring shape in PVM work
  specifically, or did I simply have the lemma in hand and reach for it twice?

## Sorry status changes

None. Open 7 → 7. Every landing is a new theorem.

## Session audit

- Build clean at start and end; full build (8680 jobs) run before the commit
  was trusted.
- `#print axioms` measured on the new declaration and on both integral routes:
  `integralBoundedContinuous` is `[propext, Classical.choice, Quot.sound]`;
  `integralBounded` additionally carries `weighted_stepFun_L2_convergence`.
- `#axiom_carrier_census` over 774,613 declarations: 161 carried axioms,
  heaviest is the refuted one at 84.
- `assert_no_sorry` + `assert_pure_kernel` on `proj_congr_of_atomic_of_range`.
- `pexp-807-01` recorded 1.0 → 2.0; `pexp-811-01` logged.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` (+105/−8)
  — `3cbfcad15`
- `JOURNAL/session-811.md`, `JOURNAL/session-811.svg` (+ mobile twin)
- `.process-experiments.jsonl`

## Activity log highlights

`discovery` on `pexp-807-01`'s split verdict (the surplus was droppable two for
two, but deference to the closure was right about what had been proved and
wrong about what is true); `proved` on `proj_congr_of_atomic_of_range`;
`discovery` + `pattern` on the sweep, with the statement-versus-proof
refinement and an explicit note that 2 of 35 were audited.
