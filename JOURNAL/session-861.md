# Session 861 — 2026-08-20 (two ropes that go slack at their ends, knotted)

## Goal

A deliberate register switch. Two iterations of instrument work — detectors,
caches, fixtures, gates — is enough of one shape, and the s289–299 retrospective
is explicit that four meta-commits in a row drains amplitude. So the target came
off the transport road: `s856` proved that reversal preserves the endpoint-rest
condition, named *"closure of the rest condition under reversal **and**
concatenation"* as the missing ingredient for a holonomy group, and left the
concatenation half open with the note that "the obstruction is already proved,
so the work knows its own shape." It did.

**Outcome:** 7 new declarations on the transport road, all pure kernel, all
guarded; the s859–s861 fixture arc closed with a planted-mutation proof rather
than a coverage number; 3 commits; full build clean.

## What we proved

- `restsAtEnds_concat` — if `A₁` rests near the ends of `[0, T₁]` and `A₂` near
  the ends of `[0, T₂]`, then `concatCoeff A₁ A₂ T₁` rests near the ends of
  `[0, T₁ + T₂]`. Four cases by `t < T₁` at each end. The two that carry the
  content are the ones where a rest window is **wider than its own piece**: when
  `T₁ < ε` a point near the *start* of the concatenation already sits past the
  seam, so `A₂`'s **lower** window has to answer for it, and symmetrically when
  `T₂ < ε` a point near the *end* is still before the seam and `A₁`'s **upper**
  window answers. Both go through because the windows are stated with `<`
  against a shifted argument and `0 ≤ T₁`, `0 ≤ T₂` are exactly what moves the
  shift.
- `RestingCoeffs T ε` + `mem_restingCoeffs` — the class as a set.
- `mapsTo_reverse_restingCoeffs : Set.MapsTo (reversal) (RestingCoeffs T ε)
  (RestingCoeffs T ε)` — **reversal is an operation *on the class***, which is
  what a group construction quantifies over and which neither coefficient-level
  lemma can express. The s799/s857 promotion idiom: name the object and the
  quantifier becomes sayable.
- `concat_mem_restingCoeffs` — the same for the binary law,
  `RestingCoeffs T₁ ε × RestingCoeffs T₂ ε → RestingCoeffs (T₁ + T₂) ε`.
- `restBump`, `restBump_restsAtEnds`, `restBump_ne_zero`,
  `concat_restBump_mem`, `concat_restBump_ne_zero_left` / `_right` — the class
  is inhabited by more than `0`, and the *concatenation* of two bumps is nonzero
  in **both** halves, so the closure lemmas are not statements about the zero
  coefficient and the seam erased neither piece.

## What we advanced but didn't complete

- **The fixture arc closed on the second `Iic`/`Iio` gap.**
  `detect-empirical-slack`'s parser handles nine `Set.*` kinds; its fixture had
  `Icc` ×16, `Ioi` ×2, `univ` ×2 and zero upper half-lines, so the upper arm —
  which is not a symmetric case but the **unguarded else** — never ran under
  test, while `Set.Iic` runs 8 times and `Set.Iio` 4 times in `Validation/`.
  Added the two-sided mirror asserting the *class*, since class is what a lo/hi
  transposition flips.
- **`prop-2026-08-20-003` (`LocMorphism`) and `-004` (`QuantumToClassicalChain`)
  both still await a decision.** Neither branch is worth building first.
- **The cutoff reparametrisation lemma is still open.** s856 named two pieces;
  this session landed the closure half. The other half — given an arbitrary `A`,
  produce a rest-at-ends `A'` with the same transport — needs a reparametrisation
  *and* an invariance theorem, and is a genuinely larger piece than the closure.
- **Ambrose–Singer is unbuilt**, and this session did not move it. What landed is
  the stability of the hypothesis class, not the group law and not curvature.

## What worked / what didn't

**Worked: reading s856's own next-step as a specification.** It said "closure of
the rest condition under reversal and concatenation," and named the obstruction
as already proved. That is a rare thing in this tree — a carry-forward item that
states its own shape precisely enough to be executed without re-deriving the
context. The proof took one build.

**Worked: promoting to the class instead of shipping a tuple.** The first draft
of the closure statement was `restsAtEnds_closed_under_both`, a conjunction of
the two lemmas — `⟨reverse, concat⟩`. It typechecks and says nothing the reader
could not have written themselves, and it had no consumer. Replacing it with
`RestingCoeffs` + `Set.MapsTo` changed what is *sayable*: "reversal is an
operation on the class" is a statement about the map, not about a coefficient.

**Worked: naming the bump.** Two anonymous `example`s carried the non-degeneracy
of the rest-at-ends class. An anonymous example is a proved fact nothing can
cite (s826), so the closure lemmas could not actually *use* the witness they
depend on for meaning. Named, `concat_restBump_mem` becomes a theorem that the
concatenation of two genuinely nonzero coefficients lands in the class.

**Didn't work: coverage as evidence that a fixture entry does anything.** Adding
the `Iic` cases moved `detect-empirical-slack` from 83 % to 84 % — a delta that
would read identically if the entries asserted nothing at all. The measurement
that settles it is a planted mutation, and it is cheap: copy the detector, move
`Iic`/`Iio` into the lower-bound tuple, run `--self-test`. Before the change:
PASS. After: FAIL, naming both entries by the class they assert.

## Proof patterns discovered

- **PROVE A FIXTURE ENTRY IS LOAD-BEARING BY PLANTING THE BUG IT EXISTS FOR.** Coverage cannot distinguish an entry that *asserts* from one that merely *executes*, and the percentage moves the same either way. Copy the detector, introduce the exact defect the entry is meant to catch, and require `--self-test` to flip PASS → FAIL naming that entry. One `cp`, one edit, two runs — and it is the only evidence that separates a test from a line of coverage. Same move `Validation/MutationTest.lean` makes on the physics side, applied to the detectors that audit it.
- **A REST WINDOW WIDER THAN ITS OWN PIECE IS WHERE A CONCATENATION CLOSURE ACTUALLY LIVES.** The `ε ≤ T` cases of `restsAtEnds_concat` are bookkeeping; the content is `T₁ < ε` and `T₂ < ε`, where a point "near the start" of the join is already past the seam and the *other* piece's window has to cover it. Any closure law over a windowed condition on a spliced domain has this shape — check the case where the window swallows the piece before writing the easy cases, because that is the one that decides whether the hypotheses need `0 ≤ T`.
- **A CONJUNCTION OF TWO PROVED LEMMAS IS NOT A CLOSURE THEOREM.** `⟨reverse, concat⟩` typechecks and adds nothing; the reader could write it. The closure statement worth having quantifies over the *operation* — `Set.MapsTo f S S` — which requires the class to be a named `Set` and cannot be phrased at the level of a single coefficient. When a carry-forward asks for "closure," the deliverable is the promotion, not the tuple.
- **NAME THE WITNESS THAT MAKES A HYPOTHESIS CLASS NON-DEGENERATE.** A class whose only known inhabitant is `0` makes every theorem over it suspect, and an anonymous `example` proving otherwise cannot be cited by the theorems that need it. `restBump` costs three lines over the example it replaced and turns "the class is inhabited" from a fact in the file into a term in the environment.

## Difficulty calibration

- `restsAtEnds_concat`: rated easy, actually easy — one build, four cases. The estimate was right for once because s856 had already located the obstruction; the calibration lesson is about the *carry-forward*, not the proof.
- `mapsTo_reverse_restingCoeffs` / `concat_mem_restingCoeffs`: rated trivial, actually trivial — both are one-line re-exports of the coefficient lemmas. The work was deciding they were the right statements.
- `restBump` promotion: rated trivial, actually trivial, and it exposed that the concatenated bump needed *two* nonzero probes (one per half) rather than one — the single-probe version would not have shown the seam preserved both pieces.
- The empirical-slack fixture: rated trivial, actually easy — the entries took minutes; the planted-mutation verification took longer and was the part worth doing.

## Literature

- **Ambrose, W. & Singer, I. M., "A theorem on holonomy", *Trans. Amer. Math. Soc.* 75 (1953) 428–443**, [doi:10.1090/S0002-9947-1953-0063739-1](https://doi.org/10.1090/S0002-9947-1953-0063739-1). The theorem this road is heading for — the holonomy algebra is generated by curvature — and the reason the *group* structure matters rather than merely the transport maps. Still unbuilt here; this session supplies stability of the hypothesis class the group would be taken over.
- **Kobayashi, S. & Nomizu, K., *Foundations of Differential Geometry*, Vol. I (Interscience, 1963), Ch. II §§4–7**, [doi:10.1002/9781118165584](https://doi.org/10.1002/9781118165584). The classical treatment of holonomy, in which loops are reparametrised to start and stop at rest precisely so that concatenation and inversion stay inside the smooth class. `RestsAtEnds` is that convention stated on the connection coefficient rather than on the loop, which is where it does its work in this formalisation.
- **Hartman, P., *Ordinary Differential Equations*, 2nd ed. (SIAM Classics, 2002), Ch. II–III**, [doi:10.1137/1.9780898719222](https://doi.org/10.1137/1.9780898719222). Picard–Lindelöf and the dependence results the surrounding module builds on; the seam-gluing question — whether a spliced solution has a derivative *at* the junction — is the one-sided/two-sided distinction Ch. II makes precise, and is the s855 obstruction the rest condition prices.
- **DeMillo, R., Lipton, R. & Sayward, F., "Hints on test data selection: help for the practicing programmer", *Computer* 11 (1978) 34–41**, [doi:10.1109/C-M.1978.218136](https://doi.org/10.1109/C-M.1978.218136). The founding mutation-testing paper, and the standard this session adopted for fixture entries: a test suite is evidence only insofar as it distinguishes the program from its plausible mutants. The `Iic`/`Iio` transposition is exactly a *competent-programmer* mutant.

## Formalization insights

The Lean lesson is about what `Set.MapsTo` buys. `RestsAtEnds A T ε` is a
predicate on a coefficient, and both closure lemmas are implications between
instances of it. Nothing in that formulation is *about* the operations — you
cannot write "reversal preserves the class" without a class, and a `Prop`-valued
predicate is not a class you can quantify over. Wrapping it as
`RestingCoeffs T ε : Set (ℝ → 𝔸)` costs one definition and one `Iff.rfl`, and
suddenly `Set.MapsTo` is available and says the thing the group construction
needs to hear. This is the third time this road has paid for the same move
(s799's exposed subdivision, s857's transport set, now the rest class), which
is enough repetitions to call it the road's idiom rather than a trick.

The surprise was in the *witness*, not the proof. I expected the non-degeneracy
probe to be a formality — the bump was already there as an `example`. Writing
`concat_restBump_mem` forced a question the example never raised: is the
concatenation nonzero in **both** halves, or does the seam construction quietly
lose one? `concatCoeff` takes the second branch at `t = T₁`, and a single probe
at `t = 2` would have said nothing about the far half. Two probes, one either
side, is what actually witnesses that the closure preserved both pieces.

Third: the `omit` lines matter more than they look. `RestsAtEnds` needs only a
`Zero`, so every lemma about it carries `omit [NormedAlgebra ℝ 𝔸]
[CompleteSpace 𝔸]`. Keeping that discipline means these results stay usable over
any normed ring — including the matrix algebras the Yang-Mills road cares about —
rather than silently acquiring the completeness hypothesis the surrounding ODE
work needs.

## In plain language

Imagine carrying a frame along a path and letting a rule turn it as you go. Two
things you always want to do with such journeys: walk one backwards, and do one
after another. It turns out those two operations are answered by different
questions about the turning rule at the join — walking backwards needs the rule
to make sense *from both sides* of a point, while doing one journey after another
only ever looks *forwards*. Last session's finding was that you cannot have both
for free.

The classical fix is to arrange that the rule goes quiet just before each end of
each journey — the frame coasts into the join and coasts out of it, so the two
rules agree there trivially. This session shows that quietness survives joining:
stitch two such journeys and the result is still quiet at *its* ends. Together
with the already-known fact that reversal keeps it quiet, the family of
well-behaved journeys is now closed under both operations, which is what you need
before you can call the collection of them a group.

The care was in one corner. If the quiet stretch is longer than the journey
itself, then a point "just after the start" of the combined trip is already
inside the *second* journey — so it is the second rule's opening quiet that has
to account for it, not the first's. That case, and its mirror at the far end, are
the whole proof.

Analogy confidence: 87/100

Breaks down where: "the rule goes quiet" is exactly right for the coefficient
vanishing, but "walk the journey backwards" hides that reversal also negates the
rule, and the picture says nothing about *why* the two-sided question is the hard
one — that is a fact about derivatives at a splice point, not about frames.

## How this connects to the mass gap

Indirectly and structurally. Yang-Mills is a gauge theory, its structure group is
`SU(n)`, and the object that connects curvature to the global behaviour of a
connection is the holonomy group. This tree can already build individual parallel
transports over a normed algebra and knows they are unitary when the coefficient
is anti-Hermitian (s851). What it has not been able to say is that the transports
form a *group*, because the two closure laws lived at incompatible derivative
grades and any hypothesis strong enough to unify them had to be shown stable
under both operations or it would degrade at every product.

That stability is what landed today. It does not prove Ambrose–Singer, does not
touch curvature, and does not narrow the gauge group — but it removes the reason
the holonomy-group statement could not be *made*. The charter's Layer 7 is where
this sits, and the honest description is that a precondition moved, not a
theorem on the Clay road.

## What should happen next

1. **The cutoff reparametrisation lemma** — the other half of s856's item, and
   now the only one left. Given an arbitrary coefficient, produce a rest-at-ends
   one with the same transport. This needs a reparametrisation *and* an
   invariance theorem, and is a genuinely larger piece than the closure was.
2. **`prop-2026-08-20-003` / `-004`** are both blocked on a decision, not work,
   and both are the same shape as the s859 `FaithfulEmbedding` finding.
3. **`detect-kernel-trust-extension` needs an import-graph fixture.** It is the
   one confirmed instance of the s859 shape that a fixture *addition* cannot
   fix — its transitive half needs a multi-file fixture, which is a redesign.
   It also produces a published number.
4. **`pexp-861-01` rechecks at s865**: whether the planted-mutation standard is
   applied to the next fixture additions or quietly skipped.
5. **The wall rotation is unchanged.**

## Open questions

- `RestingCoeffs` is closed under both laws, but the closure lemmas take `ε` as
  a *fixed* parameter shared by both pieces. Real loops arriving from different
  charts will not share an `ε`. Is the right object `⋃ ε > 0, RestingCoeffs T ε`,
  and does the closure survive taking that union — or does the union lose the
  uniformity the seam argument used?
- The mutation standard is cheap for a parser branch, where the plausible mutant
  is obvious. What is the plausible mutant for a *semantic* detector like
  `detect-unrealized-clause`, whose logic is lexical overlap? If no mutant is
  obvious, is that evidence the detector is under-specified?

## Sorry status changes

None. Open 8 (7 + 1 orphaned), permanent 26, done 677. The session added seven
sorry-free declarations to the transport road and two fixture theorems.

## Session audit (22 dimensions)

**16/22 PASS** | 6 warnings | 0 critical (unchanged from the s861 briefing)

Manual observations:

- Full build clean, six build-gated linters green.
- All seven new transport declarations verified pure kernel by `#print axioms`
  and locked with `assert_pure_kernel`.
- `make rigor-selftest`: 11/11 after the fixture change.
- The fixture entry was verified by planted mutation, not by coverage: moving
  `Iic`/`Iio` into the lower-bound tuple on a scratch copy flips the self-test
  PASS → FAIL and names both new entries; the unmodified copy passes.
- Translation fidelity: `RestsAtEnds` is Kobayashi–Nomizu's start-and-stop-at-
  rest convention stated on the connection coefficient rather than on the loop.
  The `omit` discipline keeps every lemma usable over any normed ring.

## Files modified

```
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean | 132 +++++++++----
 tests/honesty-fraud-corpus/empirical_slack_fixture.lean  |  32 +++
 scripts/detect-empirical-slack.py                        |   6 +
 docs/RIGOR-DETECTORS.md                                  |  20 +-
```

## Activity log highlights

- `strategy session_861` — register switch, deliberately: two iterations of instrument work is enough of one shape
- `proved restsAtEnds_concat` — the rest-at-ends class is closed under both transport laws
- `pattern mutation_beats_coverage` — prove a fixture entry is load-bearing by planting the bug it exists for
