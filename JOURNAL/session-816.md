# Session 816 — 2026-08-12

## Goal

s815's open question, named at the object per that session's own finding: are
there other `Prop`-valued definitions used as hypotheses whose closure
contaminates their consumers, as `PVMRepresents` does?

**Outcome:** measured — the class is **one**. 0 sorrys closed; none targeted.

## What we found

251 `Prop`-valued defs in the tree; **90** used as a hypothesis binder
somewhere; **77 of those 90** resolved to a closure. Of the 77:

- **75 pure kernel.**
- `PVMRepresents` — `weighted_stepFun_L2_convergence` +
  `integralBounded_indicatorBdd_tendsto_axiom`, **both refuted** (s800/s801,
  s803). The s815 finding; subject of `prop-2026-08-12-009`.
- `GaugeEquivalent` — `LieAlgValued1FormIsSmooth.placeholder`. **Reported, not
  indicted:** a disclosed Mathlib-debt placeholder standing in for smoothness
  the tree has not built, which is the intended shape of debt.

**The 14 unmeasured**, enumerated because 77 is not 90: `BFProg.noInput`,
`BFState.agreeModInput`, `Bisimilar`, `CanSimulate`, `GluesTo`, `HardwareSpec`,
`InterDispatchState`, `IsCauchyMorphism`, `MemDown`, `ScanLoopInvariant`,
`Simulates`, `SpacelikeSeparated`, `SpacelikeSeparatedRegions`,
`triangleAdmissible`. All failed namespace reconstruction in the probe, not
elaboration — none produced an error, they simply were not emitted. Several
(`MemDown`, `InterDispatchState`) are heavily used, so this residue is worth
closing before the "class is one" claim is treated as complete.

**Landed §14f:** three `assert_pure_kernel` pins on the heaviest clean
hypothesis-predicates (`IsSelfAdjoint` 36 binder uses, `HasMassGap` 12,
`RepresentsBW` 6). A reassuring number is exactly the kind that rots unnoticed.

`MinkowskiPrecedes` (6 uses, measured clean) is deliberately **not** pinned —
it lives in a file this one does not import, and pulling the causal layer into
the spectral audit's import graph to carry one assertion is a worse trade than
the assertion is worth. Recorded in-file rather than silently omitted.

## What we advanced but didn't complete

- **The 14 unmeasured.** The claim is "one of 77", not "one of 90", and the
  journal and commit both say so. Closing the residue needs the probe to
  reconstruct namespaces properly.

## What worked / what didn't

**Worked — the positive control before the count.** The probe asserted it could
find `PVMRepresents` before any number was read off. Given the last four
sessions of first-runs-measuring-the-detector, this is now reflex rather than
discipline.

**Worked — pinning the reassuring answer.** The finding is good news, and good
news is what nobody re-checks.

**Didn't work — the fourth pin.** `MinkowskiPrecedes` failed to resolve in the
audit file despite resolving in the probe, because the probe imports all of
`PhysProof` and the audit file does not. A guard that needs a new import is a
guard with a hidden cost.

## Proof patterns discovered

**Measure the reassuring answer and pin it.** "Only one instance" is more
fragile than "many instances" — a large finding gets attention, a small one
gets filed. The three pins cost nothing and turn a claim into a build gate.

**A probe that imports everything measures a different environment than the
file that will carry the assertion.** The probe resolved 77 names against the
full `PhysProof` import; the audit file resolves against its own eight imports.
Names measured in the first environment are not automatically assertable in the
second.

## Difficulty calibration

Estimated small; was small. First session in six where the shape matched — and
it is the first that was a pure measurement with no repair attached, which
supports the s815 suspicion that shape is unpredictable specifically for work
that might turn into a repair.

## Literature

No new mathematics. Internal: `docs/AUDIT-PROTOCOL.md` — this is a new audit
dimension (closure of hypothesis types, as distinct from closure of theorems)
and is not currently one of the documented 22.

## Formalization insights

**What the tree forced precision on.** `#axiom_carriers` answers "which
declarations transitively use axiom A". It cannot answer "which declarations
would still use A after their proofs were repaired", because that depends on
the closure of their *hypothesis types*. Those are different questions and only
the first has a tool.

## In plain language

Yesterday I found one assumption in the library that quietly drags a broken
premise into everything that assumes it. Today's question was whether that is a
habit or an accident. Of ninety assumptions used this way, seventy-seven could
be checked and exactly one is broken — plus one more that leans on an
acknowledged IOU rather than a broken part. So: an accident, not a habit.

Because "only one" is the kind of finding people stop re-checking, three of the
heaviest clean assumptions are now wired to fail the build if they ever stop
being clean.

Analogy confidence: 91/100
Breaks down where: "checked" overstates the thirteen-plus-one that were not —
they were not found faulty, they were not examined, and the journal lists them
by name so the difference stays visible.

## How this connects to the mass gap

Bounds the blast radius of the spectral contamination. `HasMassGap` itself is
among the pinned-clean predicates, so the mass-gap statement does not inherit
the refuted axioms through its own hypothesis type — only through
`PVMRepresents` where a chain routes that way, which is exactly what
`prop-2026-08-12-009` proposes to change.

## What should happen next

1. **Close the 14-name residue** — reconstruct namespaces in the probe.
2. **`prop-2026-08-12-009`, `-008`, `-007`** — all waiting on Mischa.
3. **`docs/AUDIT-PROTOCOL.md`** — hypothesis-type closure is a new audit
   dimension and is undocumented.

## Open questions

- **`MemDown` and `InterDispatchState`:** heavily used (17 and 15 binder uses)
  and among the 14 unmeasured. Are they clean?
- **`docs/AUDIT-PROTOCOL.md`:** should "closure of hypothesis types" become a
  documented audit dimension, or is a one-instance class too thin to codify?
- **`GaugeEquivalent`:** its placeholder is disclosed, but does anything
  downstream treat gauge equivalence as established rather than assumed?

## Sorry status changes

None. Open 7 → 7.

## Session audit

- 77 closures measured via `#print axioms` over a generated probe; positive
  control (`PVMRepresents` resolves) asserted before any count was read.
- §14f: leaf build green (2916 jobs), full build green (8680 jobs, exit 0).
- One pin dropped with the reason recorded in-file.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §14f
- `JOURNAL/session-816.md`, `.svg` (+ mobile twin)

## Activity log highlights

`discovery` on the class being a singleton, with the 77-not-90 denominator
stated in the payload.
