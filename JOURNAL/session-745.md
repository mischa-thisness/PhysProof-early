# Session 745 — 2026-07-27 (teardown; the arc in review)

## Goal

None set. Session 745 was allocated by session 744's warm-start and Mischa
called `make loop-end` before any work began in it.

**Outcome:** no proof work, no commits of Lean content, no sorrys touched.
This journal exists so the teardown does not publish an auto-stub (per
`feedback_write_journals.md`), and because a seven-session arc closing is worth
one page of review that is not attached to any single session.

## What we proved

Nothing in this session. What the *arc* proved, sessions 738–744, is one
object and its laws.

For a bounded self-adjoint `T` on a complex Hilbert space, the Borel-grade
projection-valued measure

```lean
spectralBorelPVM : BorelPVM H
```

is **constructed** — not assumed — from `re⟨v, f(T)v⟩`, Riesz–Markov, one real
polarization kernel, and Lax–Milgram. All four of its fields are theorems:

| field | where |
|---|---|
| `proj_empty`, `proj_univ` | s739 |
| `proj_inter` (all Borel) | s742 §10.8 |
| `proj_iUnion_disjoint` (strong) | s742 §10.9 |

with idempotence (s740, s742), the mixed law (s741), the weak-limit
identification (s740), the π-system base case (s740), and the three
ingredients of the reconstruction estimate (s743, s744) along the way.

~2,357 code LOC across seven sessions, every line sorry-free, axiom closure
exactly `{propext, Classical.choice, Quot.sound}`. No spectral axiom, neither
PVM-integration axiom, nothing from the all-sets family.

## What we advanced but didn't complete

**Stage 1 is not closed, and the arc ends with that stated rather than
softened.** The axiom being superseded asserts a PVM whose dyadic Riemann sums
converge strongly to `T`. That tie is unproved. Every ingredient exists and
what remains is arithmetic over `stepApprox`'s grid — 200–350 LOC by the
current estimate — but arithmetic is not a proof, and a `BorelPVM` bearing no
relationship to `T` satisfies all four laws proved above.

The `assert_uses_axiom_matching` control pair that would mechanically mark
supersession has been withheld since s739 and remains withheld. That is the
point of it: a caveat in prose ages, a withheld certificate is a question the
build asks every time.

## What worked / what didn't

- **Worked — reading targets backwards.** s740's whole shape came from asking
  what idempotence *reduces to* rather than how to prove it. Three reductions
  later it was `cfc_mul` twice and `ring`.
- **Worked — recon before code on each induction.** s742's Dynkin predicate was
  chosen on paper first; the natural phrasing turned out circular. Estimated
  300–400 LOC, delivered in 184.
- **Worked — one construction reused four times.** The s738 cutoff `χ` was
  built to control the support of `μ_v`. It went on to serve the isometry
  identity (s740), the cutoff-harmless lemma (s743), and the compactly
  supported identity symbol (s744). None of the three were anticipated.
- **Didn't work — forward claims.** Three of them, all wrong, all published:
  the loop-kill diagnosis (s739 log), the Cauchy estimate as "the honest
  remaining step" (s740 commit), and the tail argument (s742 *and* s743
  journals). See Formalization insights.
- **Didn't work — guessing Mathlib names.** Every session of the arc lost at
  least one build to it. The `⇑(f * g)` coercion alone cost five.

## Proof patterns discovered

Consolidated from the arc; each is stated in full in its own session's journal.

- **When a joint limit blocks you, look for two nested single limits** (s740).
  Precondition: an identity bilinear in the two indices.
- **λ-system conditions are dependencies, not checks** (s742). Phrasing an
  induction predicate is a scheduling decision about which theorems must
  already exist.
- **Orthogonality turns estimates into identities** (s742).
  `‖E(⋃f)x − Sₙ‖² = μ(⋃f) − Σ_{i<n} μ(fᵢ)` exactly — no ε.
- **Match limits, not sums, when only one side has a `HasSum`** (s743). Weaken
  the strong side; strengthening the weak one smuggles in an unproved
  obligation.
- **Look for a symbol *equal* to yours on the spectrum, not close to it**
  (s744). The calculus is blind outside `σ(T)`, so a cutoff replaces a limit
  argument with a congruence.

## Difficulty calibration

No declarations were attempted this session, so the entries below are the
arc's, consolidated. Each is a real calibration recorded in its own session's
journal at the time; none is invented for this page.

- `polarRe_add_right` (s740): rated hard, actually easy — reason: budgeted for
  the textbook Jordan–von Neumann induction plus a continuity argument; s738's
  real-homogeneity ladder already contained the `t = 2` doubling rung, so it
  closed in four vector identities and a `linarith`.
- `specProj_idem_Icc` (s740): rated hard, actually medium — reason: budgeted for
  a Cauchy estimate over a joint limit; two nested single limits made the
  mathematics routine and left only coercion bookkeeping.
- `specProj_iUnion_disjoint` (s742): rated hard, actually easy — reason: I
  budgeted an ε-argument and it is an identity, because orthogonality makes the
  squared error exactly the unexhausted mass. The largest single mis-estimate of
  the arc, in the favourable direction.
- `specProj_inter_borel_left` (s742): rated hard, actually medium — reason: the
  recon pass removed the hard part before coding; four λ-cases of three to eight
  lines each remained. Estimated 300–400 LOC, delivered in 184.
- `inner_cfc_specProj_borel` (s743): rated hard, actually medium — reason:
  structurally §10.8's induction with the operator side swapped for a fixed
  symbol; the only new work was converting a `HasSum` down to a `Tendsto`.
- `idCut_cfcApply` (s744): rated medium, actually trivial — reason: budgeted a
  `C_c`-approximation-and-limit argument; equality on the spectrum made it a
  `cfcApply_congr` in three lines.
- `norm_T_sq_eq_integral` (s743): rated easy, actually trivial — reason: it is
  s740's isometry identity at `f := id`, a lemma written two sessions earlier
  for an unrelated purpose.

The pattern across all seven: **every mis-estimate ran in the favourable
direction, and every one of them was a case where an existing result already
covered the hard part.** Not one was a case of the mathematics being easier than
expected on its own terms.

**Arc-level, and this is the calibration result worth keeping.** s741's journal
separated two kinds of prediction:

- predictions about a **method already executed** — reliable. s741 predicted
  the mixed law at ≤ 1 session and 150–250 LOC; it came in at 166.
- predictions about **where an unexplored argument will hurt** — unreliable.
  The pre-registered risk term missed five consecutive times, and every one of
  the three published-and-wrong forward claims was of this kind.

**Pricing test (bank §6), final reading for the arc.** Stage 1 stands at
**2,357 LOC** across seven sessions against the pre-registered (i) 1,200–1,800
/ (ii) 700–1,100, with the tie still open. It is 31 % past the (i) ceiling and
will finish further past it. The honest answer to the pre-registered judgment
rule is **neither column** — the mathematical-kind stage overran the
pessimistic estimate. Stage 0, an *interface*-kind stage, also tracked (i) at
819 LOC, which refutes the bank's own "interface stages track (ii)"
expectation. Both halves of the pre-registered hypothesis are now falsified by
its own instrument, which is a better outcome than a confirmation would have
been.

## Literature

No new citations this session. The arc's are recorded in sessions 739–744; the
load-bearing ones are Riesz–Markov–Kakutani (Riesz 1909, Markov 1938, Kakutani
1941) for the measures, Jordan–von Neumann (*Ann. of Math.* 36(3):719–723,
1935) for the polarization, Dynkin (1961) for the three inductions, and
Banach–Kuratowski (*Fund. Math.* 14, 1929) with Ulam (*Fund. Math.* 16, 1930)
for why the object had to be built at Borel grade rather than the all-sets
grade the axiom asked for.

## Formalization insights

**The one insight this session exists to record.** Across the arc I published
three forward-looking claims that were wrong:

1. `.session-loop-stops.log`, s739 — that `session-loop.sh resume` had been
   killed. It had not; the harness was reaping my monitoring wrapper. At s740
   the script finished while I was reporting it dead.
2. The s740 commit message — that the remaining step was a Cauchy estimate over
   a joint limit. s741 showed it avoidable, within the hour.
3. The s742 *and* s743 journals — that a tail argument `E([−n,n)) → I`
   remained. It does not exist; `μ_x` has compact support, which I proved
   myself at s738. I carried a real fact from the unbounded case into the
   bounded one, twice.

s741's heartbeat guessed the common factor was *causal claims about
infrastructure*. That was too narrow; #2 and #3 are mathematical. s744's
revision is better: the class is **forward claims about work not yet done** —
what will be needed, what will be hard, where the wall is. The kernel checks
what has been proved. The build checks what compiles. Nothing checks what I say
is *left*, and the remaining-work sections are exactly where I had been taking
quiet satisfaction in being confident and specific.

`pexp-744-01` proposes the fix with a falsifier: tag every remaining-work item
*derived* (follows from something proved), *checked* (I looked), or *assumed*
(it is what this kind of proof usually needs). The tail was the third wearing
the clothes of the first.

**The second insight, smaller.** Lemmas that *localize* an object get reused far
more than lemmas that *compute* one. `diagMeasure_compl_closedBall` — μ_v
vanishes off a ball — was proved for finiteness and became load-bearing in four
further results and dissolved a fifth. Nothing that computes a value in this
module has been reused even twice.

## In plain language

A quantum observable is an operator, and asking "is the energy in this range?"
ought to have an answer built into it: a filter that keeps the part of a state
lying in that range and discards the rest. The collection of all such filters
is what physics calls a spectral measure.

For most of this project's life that collection was assumed by an axiom. Two
weeks ago the axiom turned out to ask for too much — a filter for *any* set of
energies at all, including sets so pathological they have no notion of size,
which set theory says cannot exist. This arc built the honest version: ask only
the answerable questions, and the collection exists. Every law it must obey is
now proved rather than assumed, and the whole thing is assembled from nothing
but the numbers the operator returns when you feed it smooth test tones.

What is still missing is the calibration statement — that reassembling the
original operator out of its own filters gives back the operator. Every part
needed for that check is machined; none of them has been bolted together. Until
they are, this is a well-behaved collection of filters not yet shown to be
*this* operator's.

Analogy confidence: 90/100

Breaks down where: "filter" suggests acting on a signal in time, whereas these
act on state vectors and the "range" is a range of measurement outcomes. And
the compactness that makes so much of this work is a property of *bounded*
operators — the unbounded case, which is where Yang-Mills actually lives, does
not get it for free.

## How this connects to the mass gap

`E([0, Δ)) = 0` together with `E([Δ, ∞)) ≠ 0` is what a mass gap *means*. Both
are statements about spectral projections, and until this arc the projections
on the Yang-Mills road were carried by an axiom that is not provable in ZFC as
quantified. The charter names Layer 1 — the unbounded-operator spectral theorem
— as the highest-leverage item in the entire build queue, because Layers 9–11
(Wightman, Osterwalder–Schrader, OS reconstruction) all stand on it.

The bounded case's structure now exists constructively. It is not yet tied to
its operator, and the tie is what a mass-gap statement needs — a projection
family unrelated to the Hamiltonian says nothing about the Hamiltonian's
spectrum. That is the same gap the s739 triage found from the other side, in
`SpectralMeasure`'s decorative operator parameter, and the two threads meet at
`prop-2026-07-27-001`.

## What should happen next

1. **The dyadic grid algebra** — the only thing between here and Stage 1's
   close. Expand `‖Sₙx − Tx‖²` over `Finset.range (2*n*2^n)` with
   `ik = -(n:ℤ)*2^n + k`; `dyadic_cell_disjoint` for the diagonal term,
   `inner_specProj_T` for the cross term; collapse to `∫ (sₙ − t)² dμ_x`; bound
   by `4⁻ⁿ‖x‖²`. *Derived* — every ingredient is proved. No tail step
   (*checked*, s744). Estimate 200–350 LOC (*assumed*).
2. **Then the control pair and the supersession claim**, and the Stage-1
   close-out report against the bank's pricing test.
3. **Mischa — seven open proposals.** `prop-2026-07-05-002` is at its 30-day
   auto-expiry horizon. `prop-2026-07-23-002` and `prop-2026-07-27-001` turn on
   the same `represents`-field design and should be decided together; the object
   that field would point at now exists.
4. **Two carry-forwards, five sessions old**: a `@[simp]` bridge for the
   `⇑(f * g)` coercion, and grepping the pinned Mathlib before typing a lemma
   name.

Remaining-work items above are tagged per `pexp-744-01`.

## Open questions

- **Is avoiding the Borel functional calculus a saving or a deferral?** The arc
  reached all four PVM laws without it, reversing the textbook order. Tally so
  far: five steps cheaper, one dearer (s743's three-term expansion), one
  neutral. Unresolved, and it determines how much of Layer 1 remains.
- **Is `spectralBorelPVM` unique?** Nothing in the arc rules out a second Borel
  PVM with the same four properties. Uniqueness is bank Stage 4.

## Sorry status changes

None. Open 8, done 682, ready 7, stuck 0 — unchanged across the entire arc,
sessions 739 through 745. Every commit was a new declaration on the charter
build-queue road, not a closure of an open marker. The seven FATIGUED ranked
walls stayed in rotation and were never re-swung at.

## Session audit (22 dimensions)

Last full `lake build` (s744): **0 errors in 9250 declarations** (plus 11533
auto-generated), 6 linters passing. 89 `assert_no_sorry` certificates in
`RMKSpectralConstruction.lean`.

No new declarations this session, so no new axiom verification. The arc's
`#print axioms` results are recorded per session; every headline result is
`[propext, Classical.choice, Quot.sound]`.

## Files modified

```
JOURNAL/session-745.md, session-745.svg, session-745.mobile.svg   new
```

No Lean content changed this session.

## Activity log highlights

- `pipeline_step` — the s744 → s745 cycle.
- No cognitive events; no work was undertaken in this session.
