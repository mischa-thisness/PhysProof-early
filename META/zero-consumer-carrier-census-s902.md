# Zero-consumer census over road-001's actionable carriers (s902)

**Instrument.** A comment-stripping scanner over every `.lean` file in `PhysProof/`:
Lean's `--` line comments and nested `/- … -/` blocks (including `/-- … -/`
docstrings) are blanked before the name search, definition sites and
`assert_*` guard lines are excluded, and bare names on their own line — the shape
of the acknowledged-carrier list in `PhysProof.lean` — are excluded too.

**Why it exists.** An earlier sweep the same session used a grep with an ad-hoc
"is this line a comment?" heuristic and found **7** zero-consumer carriers. The
proper scanner finds **15**. The heuristic missed every name mentioned inside a
docstring that opened more than a couple of hundred characters earlier — which is
most of this file's cross-references. The first sweep's conclusion, written into
a commit message, was that "the zero-consumer seam is now exhausted". It was not;
the instrument was.

## The catastrophic false positive

Four of the fifteen are **terminal results**:

- `stones_theorem_forward`
- `spectralGenerator_extends` and `spectralGenerator_extends_unconditional`
- `spectralGenerator_restriction` and `spectralGenerator_restriction_unconditional`

These have no consumers because **they are the point**, not a step toward it.
They are on the Clay-road spine (s836 pins) and are named in road-001's own
`consumer` field as the results whose warrants the road exists to make real.

"Zero consumers" therefore does **not** mean "dead". For an intermediate lemma it
is evidence of deadness; for a terminal theorem it is the expected state. Any
sweep of this kind must be read by a human against the question *what is this
declaration for?*, and must never be automated into a deletion.

That is the finding worth keeping from this census, more than the list itself.

## The classified list

**Terminal — DO NOT DELETE (5).**
`stones_theorem_forward`, `spectralGenerator_extends`,
`spectralGenerator_extends_unconditional`, `spectralGenerator_restriction`,
`spectralGenerator_restriction_unconditional`.
These are `U4`'s business: restate over `PVMRepresentsBorel`, do not remove.

**Headline carriers — `U3b`/`U4` say RESTATE, not delete (2).**
`norm_integralBounded_le` (successor: `norm_pvmBorelOp_le_sharp`, same constant,
every symbol), `integralBounded_indicatorBdd_in_domain`.
Both have zero code uses, so restatement here is cheap — but `U3b`'s verify asks
for the headline contamination to be lost by restatement, and deleting a public
named result is a different act from migrating it.

**Public API, non-headline — judgment needed (3).**
`SpectralMeasure.Represents` (its own docstring says "kept for the uniqueness
chain and the legacy consumers"; the scanner says it has neither),
`integralBounded_one`, `tendsto_tfc`.

**Internal, non-headline — `U5`'s business (4).**
`cauchySeq_stepApprox_measurable_fixed` (private),
`integralBounded_tendsto_stepApprox_meas`,
`integralUnbounded_apply_eq_of_tendsto`, `mem_integralUnbounded_domain_iff`.

**Not a declaration (1).** `match_2`, compiler-generated.

## What was done with this

Nothing, beyond writing it down. The six deletions earlier in s902 were of
declarations that were private or comment-only-referenced **and** non-headline
**and** had landed axiom-free successors; that seam is genuinely worked out.
Everything above is either a terminal result, a headline carrier whose unit
prescribes restatement, or public API — none of which is mine to delete while
executing a road whose authority covers the migration.

Filed as `prop-2026-09-01-003`.
