# Session 839 — 2026-08-13 (the title said eleven and the list said ten)

## Goal

Execute the two approved carrier deletions — `prop-2026-08-13-001` (the legacy
measurable-grade uniqueness chain in `SpectralTheorem.lean`) and
`prop-2026-08-13-002` (two zero-consumer wrappers in
`DiagonalFunctionalCalculus.lean`). Both are level 2, both approved under the
s826 standing authorization for the `weighted_stepFun_L2_convergence` retirement
road, and — unlike `prop-2026-08-08-003`, which s838 found blocked on a level-3
scope question — both are independent of any decision waiting on Mischa. Every
member carries a **refuted** axiom (`weighted_stepFun_L2_convergence`, s800/s801;
`integralBounded_indicatorBdd_tendsto_axiom`, s803), so every member is
warrant-empty rather than merely unproved. Strategy going in: re-measure
member-level before touching anything, per the 3-for-3 staleness base rate this
run, then build-then-delete.

**Outcome:** both executed. 13 declarations deleted, full build clean at 8681
jobs, carrier counts measured down 70→58 and 34→25. The re-measurement earned
its keep: the closed subtree is **eleven**, not the ten the rationale enumerates,
and deleting the enumerated ten would have broken the build.

## What we proved

No new theorems — this was a deletion session. What was established, all by
measurement rather than argument:

- **The closed subtree is 11, not 10.** A comment-stripped, guard-excluded
  consumer analysis over `SpectralTheorem.lean` attributed every reference to its
  enclosing declaration. Nine of the enumerated ten form a closed set with zero
  outside consumers. The tenth,
  `proj_inner_diag_of_measurable_agreement` (a private axiom), is consumed by
  `scalarMeasure_eq_of_bounded_integrals_agree` — which the rationale never named.
  That declaration's own only consumer is `scalarMeasure_diag_eq_of_represents`,
  already inside the set. So it is simultaneously the blocker for member ten and
  dead once the set is taken as a whole. **The proposal's title said eleven; its
  body enumerated ten. The two had disagreed since s832.**

- **Deletion verified declaration-by-declaration, not by line count.** The range
  computation produced overlapping ranges (a docstring attributed to both its own
  declaration and the preceding one's over-estimated end), so a line-count check
  would have been meaningless. Comparing the declaration-name list before and
  after: 94 → 83, exactly the 11 intended, `UNINTENDED removals: NONE`.

- **The measured effect, and its one-off reconciled rather than rounded.**
  `weighted_stepFun_L2_convergence` 70 → **58** (−12);
  `integralBounded_indicatorBdd_tendsto_axiom` 34 → **25** (−9). Thirteen
  declarations were deleted but only twelve were carriers, because
  `proj_inner_diag_of_measurable_agreement` is an `axiom` — it has no proof, so
  its closure was empty and it never carried anything. The §14g table already
  recorded this with a dash in its closure column; nobody had added the column up.

- **`prop-2026-08-13-002`'s open question, settled by measurement.** The proposal
  flagged that `integralBounded_diagPVM_of_continuousAt` might earn keeping for a
  documentary purpose (stating the honest maximal reach of the dyadic-sampling
  calculus) and declined to assume the answer. Measured: `_of_pointwise` survives,
  has live consumers, and carries the same documentary role, and the explicit
  counterexample lives in the module header. So deleting both loses nothing —
  the only repair needed was the `relevance:` line, which named a theorem that
  no longer exists.

## What we advanced but didn't complete

**The prose surface is repaired but not exhaustively swept.** Ten sites were
fixed across seven files (`SpectralUniqueness.lean` ×3, `PVMIntegration.lean` ×2,
`SpectralTheorem.lean` ×2, `SpectralMeasure.lean`, `PVMMeasureIntegration.lean`,
`ClampedIntegral.lean`), plus a deletion banner on `SpectralGeneralCaseAudit.lean`
§14g. The s831 base rate was nine prose sites per five deleted declarations; at
thirteen deletions the true surface is probably larger than ten, and I stopped at
the sites that assert a deleted thing exists *in the present tense*. Sites that
merely mention a name historically were left, because rewriting a dated record is
worse than letting it read as dated.

**The remaining 58 carriers are the integral core**, and they are not this
session's shape: 26 of them are `integralBounded` / `integralUnbounded` and their
algebra in `PVMIntegration.lean`, which have live cross-layer consumers and a
built replacement grade (`integralBoundedContinuous_*`). That is
`prop-2026-08-08-005`'s territory and needs its own session.

## What worked / what didn't

**What worked: attributing references to their enclosing declaration.** A bare
`grep -c` would have said every member has many references and told me nothing.
Stripping comments (nesting-aware), excluding `assert_*`/`#check` guard lines,
and mapping each remaining hit to the declaration whose body it sits in is what
turned "many mentions" into "zero outside consumers, except exactly one." That
one exception is the whole finding.

**What didn't work, twice, the same way: `pgrep -f "scripts/lake-build.sh"`
matches its own command string.** I used it to poll the build, got "RUNNING" for
a build that had finished, and did it again a second time after already noticing
it. The log tail is the reliable check; the process table is not, when the query
contains the pattern.

**What didn't work: my first range-deletion pass produced overlapping ranges.**
The overlap was harmless — every over-extension landed inside another target's
range — but I could not know that from the line counts, which claimed 1054 lines
deleted against an actual 894. The declaration-list diff is what made it
checkable. Lesson kept: verify a structural edit against the structure, not
against the size of the diff.

**Rejected: deleting the enumerated ten and letting the build find the eleventh.**
Faster, and the build is a real check. But the failure would have arrived as a
type error deep in a 15-minute rebuild, and the diagnosis ("why does this
private axiom still have a consumer?") is exactly the measurement I would then
have had to do anyway — after burning the build.

**Rejected: keeping `integralBounded_diagPVM_of_continuousAt` for its documentary
value.** The proposal explicitly offered this. Rejected on measurement: a
warrant-empty theorem is a poor vehicle for a documentary claim, the surviving
`_of_pointwise` carries the same claim, and the counterexample the claim is
*about* is prose in the header and unaffected either way.

## Proof patterns discovered

- **A deletion list is a hypothesis about closure, and the closure has to be
  re-derived.** s828 found this once (`narrative_unit_is_not_closure_unit`: 15
  narrated declarations, 7 carriers, 8 pure, one pure one load-bearing). This is
  the second sighting and it has a sharper form: the set was under-counted by
  exactly the declaration that makes the rest deletable. The procedure that
  catches it is cheap — attribute every code reference to its enclosing
  declaration, then ask which members have consumers *outside the proposed set*.

- **When a proposal's title and body disagree about a count, the title may be the
  measured one.** Here the title ("11 private declarations") was right and the
  enumerated body was short by one, which is the opposite of the usual
  expectation that prose is more careful than a headline. They had disagreed for
  seven sessions and three sessions had cited the proposal as "fully measured."

- **An `axiom` is never a carrier of anything.** Obvious once stated, and it is
  the entire explanation for a predicted −13 landing as −12. When reconciling a
  carrier-count delta against a deletion count, split the deletions by *kind*
  first: theorems have closures, axioms are closures.

- **Verify a structural edit against structure.** Line counts, diff sizes, and
  "it built" are all weaker than comparing the list of declarations before and
  after. The check is three lines of Python and it converts "probably fine" into
  `UNINTENDED removals: NONE`.

## Difficulty calibration

- `scalarMeasure_eq_of_bounded_integrals_agree`: rated OUT-OF-SCOPE, actually
  IN-SCOPE — the proposal body never named it, yet it is the sole outside
  consumer of `proj_inner_diag_of_measurable_agreement` and its own only
  consumer is `scalarMeasure_diag_eq_of_represents`, already in the set.
- `proj_inner_diag_of_measurable_agreement`: rated CARRIER, actually NON-CARRIER
  — it is an `axiom`, so it has no proof and its closure is empty; this is the
  whole of the predicted −13 landing as −12.
- `integralBounded_diagPVM_of_continuousAt`: rated MEDIUM, actually TRIVIAL —
  the proposal's documentary-purpose hesitation dissolved once
  `integralBounded_diagPVM_of_pointwise` was measured to survive with live
  consumers and carry the same claim.
- `ib_resolvent_left_inverse`: rated EASY, actually EASY — 184 lines, the
  largest single member, no outside consumer, deleted mechanically.
- `spectralMeasure_unique`: rated EASY, actually EASY — consumed by nothing at
  all, exactly as `SpectralGeneralCaseAudit.lean` §14g recorded.
- `prop-2026-08-13-001`: rated EASY, actually EASY-BUT-MIS-SCOPED — the deletion
  was mechanical; the member set was wrong by one, in the one direction that
  would have broken the build.

## Literature

**Spectral uniqueness and why the legacy chain was warrant-empty.** The deleted
chain axiomatised, at measurable grade, the statement that two projection-valued
measures representing the same self-adjoint operator induce the same scalar
spectral measure — Kobayashi-free territory, this is Reed & Simon I, Theorem
VIII.6 (the uniqueness half of the spectral theorem). The classical proof runs
through Stieltjes inversion and the Herglotz–Nevanlinna representation of the
resolvent. The deleted axiom `scalarMeasure_agree_Ico_of_represents` gave exactly
that as its stated blocker, claiming the infrastructure "is not in Mathlib v4.30"
and would cost "~500–800 lines". Sessions 775–781 built it in-house one file over
(`SpectralUniqueness.lean`: `im_resolventSymbol` → `integral_poisson_eq_im_integral`
→ `integral_poissonKernel_eq_arctan` → `tendsto_integral_arctan_diff` →
`measure_ext_of_integral_resolvent_eq`), all pure kernel. What our development
differs on versus the textbook: the textbook states uniqueness over Borel
measures on ℝ and never needs to distinguish "all sets" from "Borel sets",
because it never contemplates the all-sets object. Lean forced the distinction,
and per the s733 Banach–Kuratowski argument the all-sets `ProjectionValuedMeasure`
the deleted chain quantified over **cannot exist** at continuous spectrum under
CH — so the statement was uninstantiable exactly where the Clay road needs it.

**On refuted axioms versus debt.** The two axioms whose carrier counts moved are
not unproved, they are *refuted* — `False` is derivable from each (s800/s801,
s803, both kernel-checked with explicit countermodels). The distinction matters
for what deletion accomplishes: removing a theorem that rests on an unproved
axiom removes a *conditional* claim; removing one that rests on a refuted axiom
removes a claim that had no warrant at all. Neither operation adds warrant, and
this session's deletions do not inherit the Borel successor's warrant either —
different PVM type, different predicate — which is what §14g's "what is not
claimed" paragraph was for.

Sources: Reed & Simon, *Methods of Modern Mathematical Physics I*, Thm VIII.6 ·
[Herglotz–Nevanlinna representation](https://doi.org/10.1007/978-3-0348-8362-7) ·
in-tree: `SpectralUniqueness.lean`, `SpectralGeneralCaseAudit.lean` §14g/§14h.

## Formalization insights

**(a) What Lean forced precision about.**

- **"Zero consumers" is a claim about a graph, and the graph has to be built.**
  The proposal stated zero code consumers and was right about nine of ten
  members. The one it was wrong about is invisible to any per-name grep, because
  the consuming declaration is *not in the list you are grepping for*. You only
  see it by inverting the question: not "who uses X" but "which members of my set
  have a user outside the set."

- **Privacy is not closure.** All eleven members are `private`, which the
  proposal correctly used to rule out cross-*file* consumers. It does not rule
  out same-file consumers, and the eleventh member was one. `private` bounds the
  search; it does not end it.

- **The kind of a declaration determines whether it can carry an axiom.** A
  theorem's closure is computed from its proof; an axiom has no proof, so its
  closure is itself. A count that mixes both and expects them to behave alike
  will be off by exactly the number of axioms.

**(b) What was surprising.**

The surprising part is which artifact turned out to be trustworthy. Three
sessions cited `prop-2026-08-13-001` as "fully measured"; its rationale is
detailed, careful, states its consumer scope in the claim rather than the
pipeline (the s830 correction), and names what it does *not* claim. And it was
under-counted by one, in the single direction that would have broken the build.
Meanwhile its one-line *title* — the least careful surface, written first — had
the right number all along. Carefulness in the prose did not correlate with
correctness of the count, because the prose was checked for honesty and the count
was never re-derived.

There is also a small structural pleasure in how the eleventh member behaves. It
is the sole outside consumer of member ten, so the ten-set is undeletable; and
its own sole consumer is member six, so the eleven-set is dead. The set is not
"ten plus one more" — it is the unique closure, and it has exactly one boundary
that the enumeration crossed in the wrong direction.

## In plain language

A demolition order listed ten rooms to knock out of a building, and its own
cover page said eleven. Walking the floor before swinging: nine of the ten are
genuinely empty and hold nothing up. The tenth cannot come out, because a room
that isn't on the list is leaning against it — and that unlisted room is itself
propped up only by rooms that *are* on the list. So it is not ten rooms plus a
mistake; it is eleven rooms that form one sealed wing, and the list crossed the
wing's boundary in the one place that mattered.

Thirteen rooms came out in the end (the wing, plus two unrelated empty closets
elsewhere in the building). Twelve loads came off the foundation rather than
thirteen, because one of the thirteen never rested on it — it was a doorway, not
a room, and the survey already said so in a column nobody had totalled.

Analogy confidence: 90/100

## How this connects to the mass gap

The `weighted_stepFun_L2_convergence` road is the spectral-theory spine of the
Yang-Mills programme: charter Layer 1 is the unbounded-operator spectral theorem,
and the Clay road's `hasMassGap` statements are ultimately statements about the
spectrum of a self-adjoint Hamiltonian, reached through projection-valued
measures. The axiom is *refuted*, so every declaration resting on it was
warrant-empty — and an inconsistent neighbourhood on the spectral road is a
soundness problem for everything downstream of it, not a debt to be paid later.

This session took twelve carriers off that road (70 → 58) without weakening a
single warranted claim, because the deleted chain's warrant was already zero and
its honest successor (`spectral_uniqueBW` / `spectral_theoremB`, Borel grade,
pure kernel) has been built since s775–s781. The remaining 58 are the integral
core, where the replacement grade also exists (`integralBoundedContinuous_*`) and
the work is re-routing live consumers rather than deleting dead ones. That is the
next session's shape, and the road's end condition — the s826 directive retires
when the carrier count reads zero — is now 58 away instead of 70.

## What should happen next

1. **`prop-2026-08-08-005` — the integral core, 26 of the remaining 58.** The
   replacement grade `integralBoundedContinuous_*` exists for every member and
   s835 measured the physics layer already migrated at 6/6 call sites. This is
   re-routing consumers, not building mathematics. MEDIUM, expect the cross-layer
   call-site count to be the price (s835: count them before pricing).
2. **A prose sweep sized to the s831 base rate.** Ten sites repaired here against
   thirteen deletions; the base rate predicts more. `make name-exists-lint`
   covers `Papers/` but not `.proposals.json` or Lean docstrings naming deleted
   siblings — worth one measured pass rather than a project.
3. **Still blocked, still Mischa's:** `prop-2026-08-08-003`'s grade question from
   s838 (abelian transport API, or non-abelian extension first). Unchanged.

### Previous predictions

- s838 predicted `prop-2026-08-13-001` at MEDIUM, ~120 lines net deletion, "key
  risk is the prose surface, which ran 9 sites per 5 deletions last time" —
  **wrong on size, right on risk**. Net deletion was ~940 lines, not 120; the
  prose surface was indeed the recurring cost at 10 sites.
- s838 predicted the member-level re-measure would matter because the staleness
  base rate is 3-for-3 — **held, and for a new reason**: not staleness (every
  named declaration existed) but under-counting.

### Predictions for next session

- `prop-2026-08-08-005` (integral core): MEDIUM–HARD, the 26 members have live
  cross-layer consumers; predicted cost is consumer re-routing, ~300 lines,
  key risk is a member whose replacement twin does not exist despite the claim.

## Open questions

- **Should the closure check be an instrument?** "Which members of this proposed
  deletion set have consumers outside it" is ~40 lines of Python, has now been
  the load-bearing check twice (s828, s839), and is exactly the question every
  future deletion proposal asks informally. It is not a honesty detector — the
  tree is not dishonest here — it is a *scoping* detector, and nothing in
  `INTEGRITY_CHECKS` occupies that slot.
- **Why did the title have the right count?** Not rhetorical: if the title was
  generated from a measurement and the rationale was written by hand, that is a
  reason to trust generated summaries over hand-written enumerations in this
  queue, which inverts the usual assumption and would be worth knowing.

---

## Sorry status changes

No sorry changed status. Thirteen sorry-free declarations were deleted; none of
them was open, and none of them was warranted.

Deleted (11, `SpectralTheorem.lean`): `integralUnbounded_idℂ_eq_of_represents`,
`ib_resolvent_left_inverse`, `resolvent_integralBounded_agree`,
`norm_tfc_idℂ_eq_of_represents`, `bounded_integrals_agree_of_represents`,
`scalarMeasure_diag_eq_of_represents`, `proj_eq_of_represents`,
`spectralMeasure_unique`, `proj_inner_diag_of_measurable_agreement` (private
axiom), `scalarMeasure_agree_Ico_of_represents` (private axiom),
`scalarMeasure_eq_of_bounded_integrals_agree`.

Deleted (2, `DiagonalFunctionalCalculus.lean`):
`integralBounded_diagPVM_of_continuous`, `integralBounded_diagPVM_of_continuousAt`.

Project axiom count −2 (both deleted axioms were private).

Scanner: see close-out banner. Carrier counts:
`weighted_stepFun_L2_convergence` 70 → 58, `integralBounded_indicatorBdd_tendsto_axiom`
34 → 25.

## Session audit (22 dimensions)

Full build clean: **8681 jobs, 0 errors**, all linting checks passed. The
two-sided `assert_axiom_carriers_confined` gate was updated in the same change —
12 names removed — and passes, which is the check that the deletion is complete
rather than partial: a stale acknowledgement fails that gate as loudly as a new
carrier does. `assert_axiom_cooccurrence_confined` (the ODE pair, s838's subject)
is untouched and still pins exactly two carriers.

Manual observations: the deletion was verified by declaration-name diff (94 → 83,
zero unintended), not by line count — the range computation produced overlapping
ranges and its line total was wrong by 160.

## Files modified

```
 PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean            | 910 +----------
 PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean |  44 +-
 PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean   |  +19
 PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean            |   +9/-6
 PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean             |   +6/-3
 PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean            |   +7/-4
 PhysProof/Analysis/UnboundedOperator/PVMMeasureIntegration.lean      |   +2/-1
 PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean            |   +2/-1
 PhysProof.lean                                                       |  -12
```

## Activity log highlights

- `strategy | prop-2026-08-13-001` — declared the member-level re-measure first,
  and named what it found: the set does not close at ten.
- `milestone | prop-2026-08-13-001` — both executed, build clean, carrier counts
  70→58 and 34→25, with the −12-not-−13 reconciled to the axiom/theorem split.
- `counterexample | prop-2026-08-13-001` — the title-versus-body count
  disagreement, and that deleting the enumerated ten would have broken the build.
