# Zero-consumer census over road-001's actionable carriers (s902)

> **This document was rewritten once.** Its first version published a list of
> fifteen names, four of which it described as terminal Clay-road results with no
> consumers. Three of those four (`stones_theorem_forward`,
> `spectralGenerator_extends`, `spectralGenerator_restriction`) **do** have
> consumers, in `StonesTheorem.lean`. The instrument was wrong, again. What
> follows is the corrected census and the full history of the instrument, which
> is the more useful artifact.

## The instrument, and its four versions

The question — *which of these declarations has no code use?* — was asked four
times in one session with four different scanners. **Three over-reported
deletability.** That is the flattering direction, and it is the direction nobody
audits.

1. **grep + a hand-rolled "is this line a comment?" test.** Missed every name
   mentioned inside a docstring that opened more than a couple of hundred
   characters earlier — most of the cross-references in these files. Reported
   **7**. On the strength of it I wrote "the zero-consumer seam is now exhausted"
   into a commit message.
2. **A real comment stripper, but excluding dot-preceded matches** (meant to
   avoid matching qualified names of *other* declarations). That also excludes
   every `E.foo` and `Namespace.foo` **use**. Reported **15**.
3. **The same, plus a "bare name alone on a line" filter** (meant to skip the
   acknowledged-carrier list in `PhysProof.lean`). That also skips every
   term-mode proof line that *applies* the declaration at the start of a line —
   the single most common shape in this codebase. This is the version that put
   the spine theorems on the list.
4. **`scripts/zero-consumer-scan.py`**, with a nine-case self-test, one case per
   shape a previous version got wrong. Reports **9**.

Only the **Lean build** caught version 3, by rejecting a deletion of
`cauchySeq_stepApprox_measurable_fixed`, which is used at `PVMIntegration.lean`
via exactly the term-mode shape the filter was eating. Nothing else would have.

**Known residual imprecision in version 4**: it does not strip string literals,
so a name appearing inside a registry string (e.g. `"tendsto_product_tfc_axiom"`
in `PhysProof/Axioms/MathLibDebt.lean`) counts as a use. That error is in the
*conservative* direction — it under-reports deletability — and is left in
deliberately.

## The finding that outlasts the count

**Zero consumers is evidence of deadness for an intermediate lemma and is the
expected state for a terminal one.** Even in the corrected list,
`spectralGenerator_extends_unconditional` and
`spectralGenerator_restriction_unconditional` — the honest companions of two
Clay-road spine theorems — have no consumers, *because being provable is their
entire purpose*.

A usage count cannot distinguish "nothing needs this" from "this is what
everything else was for". Never automate this sweep into a deletion; read every
name against *what is this declaration for?*, and let the build be the check.

## The corrected list (9 of 42 actionable carriers)

**Terminal — DO NOT DELETE (2).**
`spectralGenerator_extends_unconditional`,
`spectralGenerator_restriction_unconditional`. `U4`'s business: restate over
`PVMRepresentsBorel`.

**Headline carrier — `U3b` prescribes RESTATE, not delete (1).**
`norm_integralBounded_le`. Successor `norm_pvmBorelOp_le_sharp` (s902) gives the
same bound at the same constant for every symbol, so nothing mathematical rides
on the choice — but deleting a public named result is a different act from
migrating it.

**Public API, non-headline — judgment needed (2).**
`integralBounded_one`, `tendsto_tfc`.

**Internal, non-headline — DELETED s902 under `U5` (3).**
`integralBounded_tendsto_stepApprox_meas`, `integralUnbounded_apply_eq_of_tendsto`,
`mem_integralUnbounded_domain_iff`. Successors landed the same session
(`tendsto_pvmUnbOp`, `mem_pvmUnbDomain`, and a construction with no step
approximations in it). Build green at 11653 declarations; the confinement gate
then fired STALE on exactly these three.

**Not a declaration (1).** `match_2`, compiler-generated.

## Census movement across s902

`49 actionable → 43` (six dead declarations, first sweep) `→ 40` (three more,
after the instrument was fixed). Headline contamination `13 → 12`.

Filed as `prop-2026-09-01-004` (superseding the withdrawn `-003`, whose list was
the version-3 output).
