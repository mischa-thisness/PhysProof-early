# Session 895 — 2026-08-31 (the hypothesis that looked like bookkeeping)

## Goal

Decline the ranked #1 for the ninth consecutive session and take the Lean seat
the last seven sessions did not. `horizontalLift_unique` declined on the
standing warrant: s887 measured `target_hit_rate = 0.0` across 100 tracked
sessions with both extractors verified, and s887–s894 each declined it on
exactly that. Not re-litigated, not swung at.

The route back to the mathematics was the one the repository had been pointing
at for four sessions and nobody had followed: road-003 **U4b**, whose own note
says *"multi-session; split further when picked up"* and which nobody had
picked up in order to split.

**Outcome:** 16 commits, seven new Lean modules. road-003 U4b is split into three
sub-units and **(i) is landed** — the rectangular loop geometry U4b was priced
as needing and no module supplied. On top of it: the first fully-constructed
`W : ℕ → ℕ → ℝ` in the tree, and then **sub-unit (ii) as well** — the
normalizer removed, `g(0) = 0` upgraded from one hand-picked plaquette to the
whole odd-traversal family, `g′ > 0` proved as a value, `g′` proved to *be* the
derivative, and finally `plaqExpectation_pos`: the expectation is strictly
positive for every `β > 0`. That is the `expectation_pos` s888 refuted at
`β = 0` and priced as multi-session. Only sub-unit (iii) remains, and it is a
design question about a published type rather than a proof. **0 errors across 8722 build jobs, all linting checks passed.** Off the Lean road: the
`<`-in-math class is closed with a written rule and the live render-failure set
is now empty; The GUT Ladder tour is authored 8 of 8; the overdue
`pexp-889-02` is measured and retired.

Sorry count unchanged: 7 open, 26 permanent. Nothing was added and nothing was
softened.

## What we proved

**`PhysProof/Physics/QFT/Constructive/LatticeRectangle.lean`** — road-003 U4b
sub-unit (i), the geometry.

The gap it fills is specific and was measurable before writing a line.
`LatticeGaugeTheory.lean` types a link as `(site : Fin L → Fin d → ℤ,
direction : Fin d)` — an **infinite** type, as its own docstring concedes
("not necessarily finite without periodic identification") — so no finite
product measure can live over it. The s888 Wilson–Gibbs construction sidesteps
that with an abstract `[Fintype E]` and writes its one plaquette out by hand:
`anchorPlaquette` is four hand-picked labels on `Fin 8` carrying no geometric
meaning at all. Neither layer can express an `I × J` loop. `PlaquetteExpectation.lean`
names the three things the honest instance needs — *"β > 0, real positivity
argument, rectangular-loop geometry"* — and the third has no dependency on the
other two.

- `Site d L := Fin d → ZMod L` — periodic **by construction**. `ZMod L` wraps,
  so there is no identification lemma to discharge and `Fintype` comes free.
- `Edge d L := Site d L × Fin d`, the standard `(x, μ)` link labelling.
- `rectangleLoop x μ ν I J` — `2(I+J)` oriented edges, built as
  `forwardLeg ++ forwardLeg ++ reverseWalk (forwardLeg …) ++ reverseWalk (forwardLeg …)`.
- `loopHolonomy` — `plaqHolonomy` generalized from a `Fin 4` tuple to a `List`,
  with `continuous_loopHolonomy` by induction over the list.

**The load-bearing theorem is the agreement one.** A geometry that merely sits
beside the old one is worth little. `loopHolonomy_rectangle_one_one` and
`loopHolonomy_eq_plaqHolonomy` prove the `1 × 1` rectangle **is** the plaquette
both existing layers already use — edge for edge, orientation for orientation,
in the same order as `plaquetteVariable`'s
`U_{x,μ} · U_{x+μ̂,ν} · U_{x+ν̂,μ}⁻¹ · U_{x,ν}⁻¹`.

**The honesty repair, an hour after landing it.** The module called
`rectangleLoop` a *loop* and nothing in the build knew what a loop was. A
`List (Edge × Bool)` carries no connectivity whatsoever — `loopHolonomy` would
happily multiply four unrelated link variables and never complain — so "the
four legs, in traversal order" was a docstring claim with no forcing function.
That is precisely the defect class of the last three sessions' audits, written
into a file of my own an hour old.

- `edgeSrc` / `edgeTgt` / `IsWalk l a b` — each edge starts where the last
  ended.
- `rectangleLoop_isClosed` — the rectangle starts at `x` and returns to `x`.
  The corner identity is `shiftBy_comm` (`x + I·μ̂ + J·ν̂ = x + J·ν̂ + I·μ̂`),
  which holds for `μ = ν` too — there it is commutativity of addition — so the
  theorem needs no `μ ≠ ν` side condition.
- `not_isWalk_unreversedRectangle` — the **negative control**. `IsWalk` is worth
  exactly what it is hard to satisfy, so: take the natural mistake (flip the
  return legs' orientation bits but leave them in forward order) on the `2 × 1`
  rectangle of the side-3 lattice — the smallest case where the two orders
  differ at all, since at `1 × 1` each leg is one edge and reversing is the
  identity — and prove it is **not** a walk.

**`PhysProof/Physics/QFT/Constructive/RectangleExpectation.lean`** — the first
fully-constructed `W : ℕ → ℕ → ℝ` in the tree.

`LatticeGaugeTheory.creutzRatio` and `stringTension` both take
`W : ℕ → ℕ → ℝ` as **assumed data**, and every use so far has been a
hypothetical or the exponential toy in `creutzRatio_areaLaw`. Nothing had ever
handed those definitions a `W` that came from a measure.

- `loopObservable` — `plaqObservable` generalized to any edge list;
  `abs_loopObservable_le_one` through the s888 unitarity entry bound.
- `wilsonW P β x μ ν : ℕ → ℕ → ℝ` — the genuine Bochner integral against the
  constructed Wilson–Gibbs measure, over the constructed geometry.
- `wilsonW_one_one` — `W(1,1)` **is** the plaquette expectation
  `PlaquetteExpectation.lean` already computes. The two layers compute one
  quantity, not two.
- `wilsonW_zero_zero` — `W(0,0) = 1` **exactly**, for `N > 0`. The empty
  rectangle has empty holonomy, `tr 1 = N`, the observable is the constant `1`,
  the measure has mass one. This is the normalization `WilsonLoopExpectation`
  states in prose and never establishes, and it is the only value of `W` pinned
  exactly — so it is the check any later positivity argument has to reproduce.

**`PhysProof/Physics/QFT/Constructive/RectangleHaarPoint.lean`** — sub-unit
(ii), first half.

s888 proved the plaquette expectation is exactly `0` at β = 0 by the SU(2)
center trick, under the hypothesis `p 0 = (e₀, true)`: the flipped link
traversed once, **forward**. Both halves of that hypothesis were unexamined.

- **Orientation.** `negOneSU2` is its own inverse and central, so a *backward*
  traversal contributes `(−1·U)⁻¹ = U⁻¹·(−1) = (−1)·U⁻¹` — the same factor.
  `edgeFactor_centerFlip_hit` proves both branches; the count is
  orientation-blind by theorem rather than by hypothesis.
- **Perimeter.** `loopHolonomy_centerFlip`: for an oriented edge list of any
  length, `loopHolonomy (centerFlip e₀ * U) l = negOneSU2 ^ (hits l e₀) * loopHolonomy U l`,
  by induction, with the one rearrangement `SU(N)`'s noncommutativity forbids
  `group` from doing (`center_rearrange`).
- `wilsonW_haar_zero` — `W(I,J) = 0` at β = 0 for every rectangle traversing
  some link an odd number of times.
- `rectangle_haar_point_refutes_positivity` — instantiated on the `2 × 1`
  rectangle, for **every** plaquette family `P`. That rectangle has perimeter
  six (`rectangleLoop_length`), so it is a loop **no `Fin 4` plaquette tuple
  can express**. The failure of `expectation_pos` is a property of the family,
  not an artifact of the four-edge case.

**Three `omit [Fintype E] in` in `WilsonGibbsMeasure.lean`.** Continuity of an
edge factor, of a plaquette holonomy, and of the Wilson action are facts about
the product topology on `E → SU(N)` and never needed finiteness; Lean was
auto-including the section instance because the statements mention `E`. Strict
generalization, every call site still has `Fintype`. Lean itself reported the
third one, unprompted, the moment the first two landed and its own
unused-section-variable linter noticed the hypothesis had gone dead.

## What we advanced but didn't complete

*(This section was written before the session reached the end of the road.
`U4b-ii` did not stay incomplete — see "The positivity route, closed" below.
Left in place, corrected, rather than rewritten, because the order in which
things looked hard is part of the record.)*

**~~road-003 U4b-ii, the positivity half.~~ LANDED.** What actually happened
is that the obstruction was misidentified: three of the four obligations were
not analytic at all, they only looked it because they were stated against a
measure carrying a `β`-dependent normalizer.

**U4b-iii — filed, not made.** `WilsonLoopExpectation` as written **cannot
express** a `β > 0` restriction, which is why s888 called every instance
spec-level data. `expectation_pos` is now *true* of the constructed object on
`β > 0` and *false* on `β = 0`, and the type cannot say which. Changing that is
a change to a published structure, so it is **prop-2026-08-31-001** (level 3),
with three shapes, a recommendation, and one option — weakening
`expectation_pos` to `0 ≤` — recorded as *considered and rejected*, because it
retires a true load-bearing statement to make a type inhabitable. Nothing is
blocked on the answer.

**The empirical-anchor tour pathway** (11 stops) is still fully unauthored. One
pathway written properly was the instruction and the GUT Ladder was the pick.

## What worked / what didn't

**Worked: reading the repository's own pricing instead of re-deriving it.**
`PlaquetteExpectation.lean` already named the three ingredients U4b needs, in
its module docstring, in a sentence written by a past session. The split was
not a judgement call — it was reading a list and noticing that one item had no
edges into the other two.

**Worked: the refactor that made the theorem possible.** `rectangleLoop`'s
first form indexed its return legs with `I - 1 - k`, and `IsWalk` over that
would have been a fight with ℕ subtraction at every step. Rewriting it as
`reverseWalk (forwardLeg …)` — the same list, byte for byte — turned the proof
into two lemmas about straight runs plus one about reversal. The definition
that is easiest to *state* is not always the one that is easiest to *prove
things about*, and the two were an hour apart here.

**Worked: mutation on every control.** Five mutants this session, all caught:
the un-reversed rectangle put back in the correct order (`decide` reported it
had proved the opposite proposition), the `hits` count claimed as 2, and three
against the `<`-escaping rule. A control that has never been shown to fire is a
control nobody has tested.

**Didn't work at first: three attempts at a browser probe.** `headless: 'new'`
with `--no-sandbox` alone never navigated — `file://` timed out at 60 s, and so
did `http://localhost`, which ruled out the URL scheme I had blamed. The fix
was copying the audit harness's exact launch args
(`--disable-setuid-sandbox --disable-dev-shm-usage --disable-gpu
--use-gl=swiftshader`). Two of the three attempts were spent testing a
hypothesis about the *page* when the fault was in the *browser*, which is the
`wrong_layer_diagnoses` pattern by name.

**Didn't work: piping a one-hour background probe through `tail -80`.** It
buffers, so the run looked dead for fifty minutes and then produced only its
last 80 lines. The exit code still carries the whole run — the probe exits
non-zero if any page reports an error — but 156 per-page lines are gone. The
META file says which half is a log and which half is an exit status.

## Proof patterns discovered

**The name that asserts a property.** `rectangleLoop` is a *loop*; `IsWalk` is
what makes that a theorem. The general shape: when a definition's **name**
asserts a structural property — loop, path, measure, ordering, embedding —
nothing in the build checks the name. The property has to be stated separately
or it is decoration. Three of this session's four Lean findings are instances:
`rectangleLoop_isClosed` (my own), the `p 0 = (e₀, true)` hypothesis (s888's),
and the `unification_condition` node whose description says the couplings
converge.

**The negative control as a mutation of the definition.** `IsWalk` could have
been checked with any disconnected list. Instead the control is *the natural
mistake* — flip the bits, keep the order — which makes it test the specific
design decision the definition embodies rather than the predicate in general.
The mutation then closes the loop: restore the correct order and the control's
`decide` reports it proved the opposite proposition. The control tests the
definition; the mutant tests the control.

**Centrality as the thing that survives noncommutativity.** `SU(N)` does not
commute, so `group` and `ring` are unavailable and every holonomy rearrangement
is manual. The one fact that does survive is that `−1` is a scalar:
`center_rearrange` is the whole induction step, and once it is a named lemma
the induction is four lines. Isolating the single commuting fact before
starting the induction was worth more than any tactic.

**`omit` as a strict generalization.** Lean auto-includes an instance-implicit
section variable in a *theorem* signature whenever the statement mentions the
type, which silently attaches unused hypotheses. `omit [C X] in` removes them,
and the unused-section-variable linter then reports the *next* one — the
generalization cascades, one warning at a time.

## Difficulty calibration

- `LatticeRectangle` geometry: rated a construction with no proof content, actually correct — but the `IsWalk` addendum, unrated because unplanned, was the half that mattered
- `rectangleLoop_isClosed`: rated fiddly ℕ-subtraction bookkeeping, actually zero subtraction — the `reverseWalk` refactor deleted the difficulty rather than solving it, and I only saw that after writing the hard version's first two lemmas
- `loopHolonomy_centerFlip`: rated a short induction, actually a short induction plus one named centrality lemma — the first draft inlined the rearrangement into the induction step and cost three build cycles; extracting it cost none
- `edgeFactor_centerFlip_hit`: rated the same as s888's forward-only case, actually the *only* new mathematics in the module — the backward branch is where "orientation does not matter" is discharged
- the `<`-in-math rule: rated "a small piece of real work" by s894, actually small — but the boundary case (`i<2n`) was found by my own self-test failing on my expectation, not by analysis
- `puppeteer` probe: rated a five-minute script, actually three failed attempts — the launch args, not the page, and I tested the page twice first

## Literature

- **Wilson, K. G. (1974).** "Confinement of quarks,"
  [*Phys. Rev. D* **10**, 2445](https://journals.aps.org/prd/abstract/10.1103/PhysRevD.10.2445).
  The paper that defines the object this session constructed: gauge fields
  quantized on a discrete lattice as angular variables with exact gauge
  invariance, and the strong-coupling expansion as *sums over all surfaces on
  the lattice joining quark paths*. The rectangular loop is the boundary of
  such a surface, which is why the perimeter `2(I+J)` and the enclosed area
  `I·J` are the two numbers the Creutz ratio plays against each other.
- **Elitzur, S. (1975).** "Impossibility of spontaneously breaking local
  symmetries,"
  [*Phys. Rev. D* **12**, 3978](https://link.aps.org/doi/10.1103/PhysRevD.12.3978).
  Read for the GUT Ladder narration: only gauge-invariant operators can have
  non-vanishing expectation values, so the naive reading of the Higgs mechanism
  as spontaneous breaking of a *gauge* symmetry is wrong, and the repair is the
  Fröhlich–Morchio–Strocchi reformulation
  ([Elitzur's theorem](https://en.wikipedia.org/wiki/Elitzur%27s_theorem)).
  Both are placeholder axioms in `SymmetryBreaking.lean`, and the tour stop now
  says so.
- **HTML Standard, §13.2.5.6 "Tag open state."** The tag-open state consumes an
  ASCII alpha and otherwise emits `<` as a character token. This is the whole
  content of the `<`-in-math rule's boundary: `i<j` is eaten by the parser and
  `i<2n` is not, so the fix reaches exactly the first.
- **KaTeX supported functions** —
  [katex.org/docs/supported.html](https://katex.org/docs/supported.html).
  `\lt` is a supported alias for `<` in both KaTeX and MathJax, which is why the
  escape uses it rather than `&lt;`: the character never reaches the HTML
  parser, on module papers (KaTeX) and pillar papers (MathJax) alike.
- **Creutz, M. (1980).** "Monte Carlo study of quantized SU(2) gauge theory,"
  *Phys. Rev. D* **21**, 2308 — the ratio `LatticeGaugeTheory.creutzRatio`
  implements, and the reason `W : ℕ → ℕ → ℝ` is the shape it is.

## Formalization insights

What Lean forced precision on today is the difference between a **list** and a
**path**. Informally they are the same object: a Wilson loop *is* the sequence
of links you walk. In type theory they are not remotely the same — `List (Edge
× Bool)` is a free monoid over a product type and knows nothing about which
site any edge touches, so `loopHolonomy` is total on lists that are not loops,
not paths, not connected, not anything. Every physics text draws the rectangle
and the drawing carries the connectivity. The formalization carries none of it
unless someone writes `IsWalk`.

The second thing Lean forced was that **orientation-blindness is a theorem
about the group, not a convention.** The reason a backward traversal of the
flipped link picks up the same factor is `(−1)⁻¹ = −1` together with centrality
— two facts about `SU(2)`, neither of which is visible in the informal picture
of "flip a link". s888's hypothesis was not wrong; it was a place where the
picture and the type theory had not been reconciled, and reconciling them
turned a single-loop result into a family.

## In plain language

Think of a Wilson loop as a walking tour of a city block. You start at a
corner, walk east along four streets, north along two, back west along the same
four one storey up, and south along two to where you began.

What the computer had, before this session, was not a tour. It was a **list of
street names with a direction beside each** — and nothing anywhere checked that
the streets connect. You could hand it four street names from four different
cities and it would compute an answer, confidently, and the answer would be
meaningless. The word "loop" was doing all the work, and the word was in a
comment.

So the first job was writing down what a tour *is*: each street starts where
the last one ended. Then proving the rectangle is one. Then — and this is the
part I would have skipped a year ago — checking that the definition can be
*failed*. I built the tour with two streets listed in the wrong order, the
mistake anyone would make, and proved the computer rejects it. Then I put those
two streets back in the right order and confirmed the rejection turns into an
acceptance. A check that has never said no is not a check.

The second job was about a light switch. There is a trick for showing a
particular average must be zero: flip the sign on one street, and if the tour
walks that street an odd number of times, the whole answer flips sign — and a
number equal to its own negative is zero. The previous session used this trick
but only for a tour that walks the flipped street *forwards*, once. It turns
out the direction never mattered — walking a flipped street backwards flips the
sign just the same — and neither did the number of streets. So a result about
one four-street block is now a result about every tour with an odd number of
passes, and the example I chose is a six-street tour that the old machinery
could not even write down.

The tour metaphor is faithful for connectivity and orientation, and it is
honest about the sign-flip trick being a *parity* argument. Where it breaks:
streets in a city commute and `SU(2)` matrices do not, so "walk the same
streets in a different order" is harmless for a tourist and changes the answer
here. That noncommutativity is the reason the return legs must be reversed
rather than merely re-signed, and the metaphor cannot show it.

Analogy confidence: 87/100

## How this connects to the mass gap

Directly, through the D1 summit ladder. M1 is the constructed Wilson–Gibbs
measure (road-003, U1–U5 landed s888); M2 is correlation decay at small β; and
the honest rung-3 restatements of `latticeGapSurvivesContinuumLimit_unconditional`
and `uv_stability` quantify over exactly these defined objects. Until today the
ladder had a measure and a single-plaquette observable and no geometry — and
the confinement criterion that makes any of it a mass-gap statement is an
**area law for rectangular loops**, `W(I,J) ~ exp(−σ·I·J)`, which needs `I` and
`J` to exist as indices of a real object.

They now do. `wilsonW` is the first `W : ℕ → ℕ → ℝ` the repository can hand to
`creutzRatio` without the argument being a hypothetical, which means the string
tension `σ` — the energy per unit length of the confining flux tube, the
quantity paired with the gap `Δ` in every confinement argument — is for the
first time a functional of something constructed rather than a functional of an
assumption.

What has *not* happened: no area law, no positivity, no `σ > 0`. The Haar-point
result runs the other way — it proves the expectation is exactly zero at β = 0
for a whole family — and that is the value the confinement argument has to move
away from.

## What should happen next

- **prop-2026-08-31-001 needs an answer** — where `β` lives in
  `WilsonLoopExpectation`. Recommendation is (b), a second structure carrying
  `β`, because it breaks nothing and loses nothing. Not urgent: nothing is
  blocked on it.
- **`I = J = L`** is the one rectangle both Haar-point witnesses miss. Whether
  its expectation is nonzero there or merely invisible to the center trick
  needs real Haar integration — the holonomy is a word in which each link
  appears once as `U` and once as `U⁻¹`, non-adjacently, and `E[tr(ABA⁻¹B⁻¹)]`
  is not zero in general.
- **The area law.** `wilsonW` exists now, so `creutzRatio (wilsonW …)` is a
  real number. Whether it is *positive* — confinement — is the next summit
  question, and it is M2 on the D1 ladder rather than anything on this road.
- **The empirical-anchor tour pathway**, 11 stops, still fully unauthored.
- **The `.papers-db` drift.** Two files where the on-disk HTML is *ahead* of the
  database (`BlackHoleShadowTest`, `FundamentalConstantsTest`). Reverted by hand
  in s894 and again here. Either regenerate the database or write the guard;
  reverting by hand a third time is the wrong answer.

## Open questions

- ~~**Is `rectangleLoop` a *simple* closed path?**~~ **Closed the same
  session.** `rectangleLoop_hits_le_one`: for `μ ≠ ν`, `I, J ≤ L` and
  `L ∤ I`, `L ∤ J`, **no link is traversed twice**. The hypotheses are exactly
  the non-degeneracies — `I, J ≤ L` stops a single leg retracing itself,
  `L ∤ I`, `L ∤ J` stop the two parallel legs landing on the same line — and
  `not_hits_le_one_wrapped` exhibits the failure on the other side of them
  rather than asserting it. "Rectangle" is now as checkable as "loop".
- ~~**Does the odd-traversal hypothesis ever fail?**~~ **Answered, later the
  same session** — see *A second Lean pass* below. It fails exactly when the
  rectangle wraps: at `J = L` the far `μ`-leg sits at `x + L·ν̂ = x`, so it *is*
  the near leg and the base link is traversed twice.
  `hits_rectangleLoop_base_wrapped` proves the count is exactly `2` there. The
  set is not empty, and the `¬ (L ∣ J)` hypothesis is measured rather than
  convenient.
- ~~**Is the base link the right witness in the wrapped case?**~~ **Checked,
  and the answer reversed my conclusion.** At `J = L` the `ν`-link `(x, ν)` is
  still traversed exactly once — legs 2 and 4 run along *different* lines
  whenever `L ∤ I` — so the trick applies with a different witness and the
  wrapped rectangle is reachable after all. `hits_rectangleLoop_base_dual` and
  `wilsonW_haar_zero_of_ne_dual`. I had written "a rectangle this argument
  genuinely cannot reach" into a docstring; it is corrected in place.
- **What is actually out of reach**, now that both witnesses exist: only
  `I = J = L`, where both leg-pairs coincide and every count this argument can
  see is even. Whether the expectation is nonzero there, or merely invisible to
  the center trick, is open.
- **Ninth consecutive decline of the ranked #1.** The warrant is measured and
  holds. But nine declines is now itself a fact about the ranking instrument,
  not just about the target, and no instrument has been asked to explain why it
  keeps producing a target with a measured hit rate of zero.

## A second Lean pass — the count as a theorem

The open question above was answerable in the same session, so it was answered
rather than carried.

`wilsonW_haar_zero` was conditional on *some* link being traversed an odd
number of times, and the only way to discharge that was `decide` on a concrete
lattice — which does not scale and does not say *why*. Now:

- `hits_append`, `hits_reverseWalk`, `hits_forwardLeg` — the count splits over
  the four legs, and reversing with flipped bits does not change it.
- `hits_forwardLeg_dir_ne` — a leg running in direction `ν` never traverses a
  `μ`-link. Legs 2 and 4 contribute nothing.
- `hits_forwardLeg_site_ne` — the far `μ`-leg sits at `x + J·ν̂`, a different
  site from `x` exactly when `L ∤ J`. Leg 3 contributes nothing.
- `hits_forwardLeg_base` — the near leg traverses `(x, μ)` **once**:
  `shiftBy x μ k = x` forces `L ∣ k` (through `ZMod.natCast_eq_zero_iff`), and
  `k < I ≤ L` forces `k = 0`.
- `hits_rectangleLoop_base` — the four together: **exactly one**, for `μ ≠ ν`,
  `0 < I ≤ L`, `L ∤ J`.
- `wilsonW_haar_zero_of_ne` — so `W(I,J) = 0` at `β = 0` over an explicit
  infinite family, with no `decide` and no concrete lattice.

**And the hypothesis is exhibited as load-bearing.**
`hits_rectangleLoop_base_wrapped` proves that at `J = L` the count is exactly
`2`. A restriction that is only ever *stated* is indistinguishable from one
adopted for convenience; this one has a witness on the other side of it.

Both counts are cross-checked two independent ways — derived from hypotheses,
and evaluated by the kernel with `decide` on the 2-D side-3 lattice — and the
routes agree at `1` and at `2`. Four `example`s in the file carry that
agreement, so a later change to either route has to break the other too.

**Then the limit I had just stated turned out to be wrong, and checking it was
cheap.** I wrote that `J = L` is "a rectangle this argument genuinely cannot
reach" — into a docstring, in the register of a result. It is not. The base
`μ`-link is traversed twice there, but the `ν`-link `(x, ν)` is still traversed
*once*: legs 2 and 4 run along `x + I·μ̂` and `x`, which are different lines
whenever `L ∤ I`, so only leg 4 can hit `(x, ν)` and it hits it exactly once.
`hits_rectangleLoop_base_dual` and `wilsonW_haar_zero_of_ne_dual` are the dual
statements, and the docstring is corrected in place rather than left standing.

What the pair actually establishes is that **the witness must be chosen**, not
that some rectangles escape. Between them they cover every rectangle with
`0 < I ≤ L` and `0 < J ≤ L` except `I = J = L`, where both leg-pairs coincide.

What remains of sub-unit (ii) is now only the `g'(β) > 0` half: differentiation
under the integral sign against `wilsonGibbs`, plus ruling out `f ≡ 0` a.e.

### Simplicity — the second unchecked name

`IsWalk` made "loop" a theorem and left "rectangle" doing informal work in
exactly the same way. A closed path may retrace itself, and for `I ≥ L` this
one does.

- `countP_le_one_of_unique` — a general list lemma the repository lacked: a
  `Nodup` list on which the predicate can hold at most once has `countP ≤ 1`.
- `hits_forwardLeg_le_one` — no leg traverses a link twice, provided it is no
  longer than the lattice side: `shiftBy y μ a = shiftBy y μ b` forces
  `a ≡ b (mod L)`, and `a, b < n ≤ L` promotes that to `a = b`.
- `hits_forwardLeg_of_coord_ne` — a `μ`-leg never leaves the line it started
  on, which is what separates the two parallel legs.
- `rectangleLoop_hits_le_one` — the three combined, by a case split on the
  direction of the queried link and then on which of the two parallel lines it
  sits on.

`not_hits_le_one_wrapped` is the control, and it is a **witness rather than a
mutation**: at `J = L` the base link is traversed twice, so the bound is
provably false there. The control and the theorem share no proof. And the
anchor's simplicity is established twice over — from the theorem, and by
kernel evaluation over all eighteen links of the 2-D side-3 lattice.

## The positivity route, closed — and U4b-ii landed

After the geometry was fully characterised the session kept going down the
road, and **sub-unit (ii) is landed**. The single-plaquette route has four
analytic obligations plus a bookkeeping step. All five landed today.

**1. The normalizer, removed** — `GibbsDensityIntegral.lean`.

Every statement about how a Gibbs expectation depends on `β` had to look
through a `withDensity` *and* a scalar whose value is itself a `β`-dependent
integral. That is the actual reason U4b-ii read as hard: the mathematics of the
argument is about a **fixed** measure, and only `Z⁻¹` made it look otherwise.
`integral_gibbsMeasure` does the unfolding once; `gibbs_expectation_pos_iff`
observes that `partitionZ_pos` makes `Z` sign-irrelevant, so

```
0 < ∫ g dμ_β   ↔   0 < ∫ exp(−β·S)·g dμ
```

with the right-hand side an integral against **product Haar**.

**2. `g(0) = 0`** — `RectangleHaarPoint.lean`, earlier today, and for the whole
odd-traversal family rather than one hand-picked plaquette.

**3. `g′ > 0` as a value** — `LoopObservableNondegenerate.lean`.

At the identity configuration every edge factor is `1` — forward gives `1`,
backward gives `1⁻¹ = 1` — so the holonomy of *any* oriented edge list is the
identity, `tr 1 = N`, and the observable is exactly `1`. That is a **point**,
not an a.e. statement, and it is what makes the integrand non-degenerate:
`f²·exp(βf)` is continuous, non-negative, and equal to `exp β > 0` there, so
`integral_pos_iff_support_of_nonneg` plus `IsOpenPosMeasure` gives a strictly
positive integral. One shim was needed — `suHaar` is a `def`, which hides
`haarMeasure`'s `IsOpenPosMeasure` from instance search, the same trap s888
documented for `IsMulLeftInvariant`.

**4. `g′` *is* the derivative** — `HaarMomentDerivative.lean`.

`hasDerivAt_integral_of_dominated_loc_of_deriv_le`, and **the domination is a
constant**. That hypothesis is normally where this argument costs its work;
here `|f| ≤ 1` is the s888 unitarity entry bound, so on the unit ball around
`β` the derivative integrand is bounded by `exp(|β| + 1)` — integrable against
a probability measure with nothing to prove. This is the one place where
compactness of the configuration space pays *directly* rather than through a
chain. `strictMono_of_deriv_pos` then gives `g(β) > 0` for every `β > 0`, and
`haarMoment_rectangle_pos` / `_dual` join all four on the rectangle family.

**5. And then the bookkeeping** — `PlaquettePositivity.lean`. Two identities:
`wilsonGibbsAction_singleton` (for a *one*-plaquette family the action is
exactly `S = 1 − f`) and `plaqIntegrand_eq` (so `exp(−βS) = exp(−β)·exp(βf)`,
and the constant factors out of the integral). After that
`gibbs_expectation_pos_iff` turns positivity of the expectation into positivity
of the Haar moment.

**`plaqExpectation_pos` — `0 < plaqExpectation {p} β p` for every `β > 0`.**

This is the `expectation_pos` s888 priced as "β > 0 plus a real positivity
argument, multi-session". `su2_anchor_zero_at_haar_positive_beyond` states the
whole arc in one theorem: the **same** anchor plaquette against the **same**
constructed measure is exactly `0` at `β = 0` and strictly positive for every
`β > 0`. s888 proved the left half and called it a refutation of
`expectation_pos` — it was, of the version that quantifies over all `β`. This
is what survives, and the `β > 0` in it is *forced by the theorem that refuted
the naive form* rather than chosen to make an argument work.

**road-003 U4b-ii is LANDED.** `road.py next` points at U4b-iii.

**What this is still not.** An instance of `WilsonLoopExpectation`. That
structure as written **cannot express** a `β > 0` restriction at all — exactly
why s888 called every existing instance spec-level data — so deciding where `β`
lives in it is a change to a published type, and therefore a proposal rather
than an edit. That is sub-unit (iii), and it is the only thing left.

## Sorry status changes

None. 7 open, 26 permanent, 3 vacuous — unchanged. No `sorry` was added; three
new modules landed sorry-free with 35 `assert_no_sorry` / `assert_pure_kernel`
guards between them.

## Session audit

- **Build:** clean, 0 errors in **11388** declarations with 6 linters (+92
  over s894's 11296), 8723 jobs, all linting checks passed.
- **New Lean modules:** 7 — `LatticeRectangle`, `RectangleExpectation`,
  `RectangleHaarPoint`, `GibbsDensityIntegral`, `LoopObservableNondegenerate`,
  `HaarMomentDerivative`, `PlaquettePositivity`.
- **Guards:** 80 `assert_no_sorry` / `assert_pure_kernel` across the seven.
- **Road:** road-003 U4b split into i/ii/iii; **(i) and (ii) both landed**;
  `road.py next` points at (iii).
- **Mutants run:** 5. Caught: 5. Plus two witness-based controls
  (`not_isWalk_unreversedRectangle`, `not_hits_le_one_wrapped`) which share no
  proof with the theorems they guard.
- **Road:** road-003 U4b split into three; U4b-i landed; `road.py validate` and
  `--self-test` green (5/5 fixtures, live DB valid).
- **Process experiments:** `pexp-889-02` recorded (814312 → 816336, regressed
  against direction "lower") and retired per its own pre-registered falsifier —
  the contract decision is still gated on Mischa, so this measured the absence
  of the change.
- **Papers:** exporter self-test 10/10; 236 generated pages re-scanned; live
  render-failure set empty.
- **Atlas:** tour narration 36 → 44 of 75 stops; `graph-audit` unmatched-key
  check passes on all 8 new keys.

## Files modified

| file | what |
|---|---|
| `PhysProof/Physics/QFT/Constructive/LatticeRectangle.lean` | **new** — the geometry, `IsWalk`, the closure theorem, the negative control |
| `PhysProof/Physics/QFT/Constructive/RectangleExpectation.lean` | **new** — `wilsonW`, the first constructed `W : ℕ → ℕ → ℝ` |
| `PhysProof/Physics/QFT/Constructive/RectangleHaarPoint.lean` | **new** — the center trick for any odd loop |
| `PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean` | three `omit [Fintype E] in` — strict generalization |
| `PhysProof.lean` | three imports |
| `scripts/export-papers-html.py` | the `<`-in-math rule, the empty-environment strip, the rewrite-count report, `--self-test` |
| `Papers/modules/*.html` (15) | 29 escapes + 1 environment strip |
| `META/papers-render-audit-2026-08-30.md` | the s895 half: the rule, the verification, the `.papers-db` drift trap |
| `scripts/atlas-tour-narration.json` | The GUT Ladder, 8 stops |
| `.roads.json` | U4b split into i / ii / iii |
| `.process-experiments.jsonl` | `pexp-889-02` measured and retired |

## Activity log highlights

`proved lattice_rectangle` · `discovery lattice_rectangle` (the loop that was
not checked to be a loop) · `proved rectangle_haar_point` · `discovery
papers_render` (the `<` class closed) · `insight atlas_tour` (the placard that
contradicted its own file). Heartbeats 634 and 635.
