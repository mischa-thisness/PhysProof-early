# Session 831 — 2026-08-12 (the wing is clean; the corner is named)

## Goal

Complete `prop-2026-08-12-015` steps 2–3 on `AntiunitaryFunctionalCalculus.lean`
— delete the five measurable-grade carriers of the REFUTED
`weighted_stepFun_L2_convergence` now that s830's continuous-grade twins have
had a full clean build of separation. This is the last iteration of the run.

**Outcome:** 5 carriers deleted, carrier gate 75 → 70 (84 → 70 across the run),
5 prose surfaces repaired, full build clean, proposal closed with both of its
own corrections recorded.

## What we proved

No new theorems — s830 proved the five replacements and this iteration removed
what they replace. The kernel-checked content of the session is the **absence**:
the two-sided `assert_axiom_carriers_confined` gate now names 70 declarations
where the run opened at 84, and it fails on a stale acknowledgement as well as
a new carrier, so the number is not a claim.

## What we advanced but didn't complete

- **The CPT road's indicator instance.** Streater–Wightman Thm 4-4 consumes the
  real-*indicator* commutation, and an indicator is not continuous, so
  `commutes_integralBoundedContinuous_of_fixed` does not cover it. That gap is
  now **named and narrow** rather than a warrant-empty module, and it is stated
  in three places in-file so the deletion cannot imply otherwise. Whether it
  transfers at Borel grade is the run's closing open question.

- **`prop-2026-08-12-009`** — the `PVMRepresents` → `PVMRepresentsC` predicate
  swap. Foot landed s828 (`clampedIntegralUnbounded_eq_of_representsC`); the
  next link, `scalarMeasure_agree_Ico_of_represents`, is untouched and is the
  gate on the remaining five.

## What worked / what didn't

- **Build-then-delete, with a full clean build between the two commits.** The
  five twins landed first, an 8680-job build passed, then the five carriers came
  out. The ordering was not tidiness: s830 measured that it is *forced*, since
  `integralBounded_congr_proj` and `integralBounded_congr_fun` exist only to serve
  `conjCLM_integralBounded_of_fixed` and `commutes_integralBounded_of_fixed`.
- **Repairing every surface the deletion touched, not just the code.** Nine prose
  sites named the deleted theorems as live: the module header's five bullets, the
  `@dashboard` `desc` and `relevance`, `DiagonalFunctionalCalculus.lean:17`,
  `DiagonalCPTInstance.lean:41`, and the closing inline `example`. Leaving any is
  the `prop-2026-08-12-012` class in miniature — a deletion whose own
  documentation still asserts the deleted thing.

- **The `@dashboard` fields were the most misleading of the nine.** `desc` said
  "for every real-valued bounded **measurable** f" and `relevance` said "every
  window indicator and bounded transform is Θ-symmetric". Both were accurate
  about `commutes_integralBounded_of_fixed` and both would have survived the
  deletion describing nothing. They now say *continuous* and name the indicator
  case as an open gap — and unlike a docstring these feed the live dashboard, so
  a stale one is a public claim rather than a private one.

**Didn't work — nothing this iteration.** The two failures of this run both
happened earlier: s830's "zero consumers" scope error, and s829's proxy that
fired 18/18. Both are recorded against their own proposals rather than smoothed
over.

## Proof patterns discovered

- **A deletion has a documentation surface, and it is larger than the code
  surface.** Five declarations came out; nine prose sites had to move. The
  reliable enumeration is: the module header's declaration list, the
  `@dashboard` `desc`/`relevance`, every downstream docstring that names the
  theorem, the inline `#check`/`example` regression block, and the two-sided
  carrier gate. `make name-exists-lint` catches only the first kind.

- **When a replacement narrows scope, say so in the deletion note, not only in
  the replacement's docstring.** The reader who arrives at the gap is reading
  the *hole*, not the new theorem. The `DELETED session 831` note carries the
  indicator caveat for exactly that reader.

## Difficulty calibration

- `integralBounded_congr_proj`: rated BLOCKED (s830, three in-file consumers),
  actually EASY once the twins existed — the consumers were deleted alongside.
- `commutes_integralBounded_of_fixed`: rated BLOCKED, actually EASY for the
  same reason — the sub-DAG comes out whole or not at all.
- `conjCLM_integralBounded`: rated EASY-to-delete, actually EASY — but the
  prose repair around it was four times the size of the deletion.
- `AntiunitaryFunctionalCalculus` as a whole: rated `prop-007`-shaped in s829
  (two theorems, prose repair), actually **build-then-delete across two
  sessions** — five twins, five deletions, nine prose sites.
- `commutes_integralBoundedContinuous_of_fixed`: rated MEDIUM-HARD in s829,
  actually TRIVIAL in s830 — one `tendsto` lemma name swapped.
- `integralBoundedContinuous_congr_fun`: rated EASY-by-import, actually
  EASY-by-reproof — `integralBoundedContinuous_congr_symbol` is downstream in
  `StonesTheorem.lean`, so eleven lines locally beat an import inversion.
- `conjCLM_integralBoundedContinuous_of_fixed`: rated MEDIUM, actually TRIVIAL —
  `rw` the main twin, then `integralBoundedContinuous_congr_proj`.

## Literature

**Jost's CPT theorem**, Jost (1957), *Eine Bemerkung zum CPT-Theorem*, Helv.
Phys. Acta 30, 409–416; Streater & Wightman, *PCT, Spin and Statistics, and All
That*, Thm 4-4. The theorem's operator-level content — an antiunitary
involution fixing every spectral projection commutes with every real bounded
Borel function of the observable — is exactly what this module states, and the
textbook proof uses the **indicator** of a spectral window. That single word is
the whole remaining gap: `integralBoundedContinuous` covers continuous symbols,
and a window indicator is the canonical discontinuous one. The textbook does
not distinguish the cases because on paper "bounded Borel function" is one
class; in Lean it is at least three constructions with three different axiom
closures, and the one Thm 4-4 needs is the one that was refuted.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **A deleted theorem leaves a documentation shadow that still typechecks.**
  Prose is not checked, so five deletions left nine sentences asserting things
  about names that no longer exist. Only the two-sided carrier gate and
  `assert_pure_kernel` fail loudly; docstrings and `@dashboard` fields fail
  silently and publicly.
- **The `@dashboard` `integrity: 100` field is not an axiom-closure claim.**
  This module carried `integrity: 100` throughout the period in which five of
  its eight declarations were warrant-empty. That field is hand-maintained and
  measures something else; anyone reading it as a purity signal is reading it
  wrong.
- **Scope narrowing is a first-class outcome and needs a first-class
  statement.** The honest end state here is *a smaller theorem plus a named
  gap*, not *the same theorem re-proved*. Nothing in the tooling distinguishes
  those two, so the distinction has to be written — three times, at the
  deletion note, the twin's docstring and the module header, because readers
  arrive at different doors.

**(b) What was surprising.**

The prose repair was four times the size of the deletion. Five declarations, a
few dozen lines; nine sentences across four files, and two of them shipped to a
public dashboard. The code was the small part of removing the code.

## In plain language

We took out five old proofs that were resting on a statement later shown false,
and we had already put five new ones underneath them — so the room stays
usable. What took the time was not pulling up the boards. It was finding every
sign in the building that pointed at the old room: the notice on the door, the
two entries in the public directory, the two arrows in nearby corridors, and
the little demonstration model in the lobby. Signs do not fall down when the
thing they point at is removed; they just start lying.

And one corner of the room genuinely did not get new boards. The textbook
result this module exists to serve needs a measurement that switches on and off
sharply, and the new floor only covers the smoothly-varying ones. That corner
is now roped off with a label, which is a smaller and truer thing than the
whole room having a floor nobody had checked.

Analogy confidence: 86/100

Breaks down where: a roped-off corner is still part of the room, whereas the
indicator case is not a *gap in a proof* so much as a statement the project no
longer asserts at all — closer to removing a claim from a brochure than to
closing off a space.

## How this connects to the mass gap

`cpt_preserves_mass_gap` sits on the Yang-Mills road and needs the
spectral-window commutation this module supplies. Before this run, that step
was stated over the measurable grade and therefore rested on a refutation: the
CPT leg asserted its commutation without establishing it, and nothing in the
build said so. After it, the leg has a warranted form for continuous symbols
and a named, one-word gap for the indicator instance the textbook proof uses.

That is a *smaller* claim than the project had a week ago, and a true one. The
Clay road does not get shorter by asserting more; it gets shorter by knowing
which steps are real. Across this run the refuted axiom's declared reach fell
from 84 declarations to 70, and the two roads it sat on most heavily — the
Osterwalder–Schrader two-point fragment and the CPT commutation step — are now
either clean or precisely bounded.

## What should happen next

1. **`scalarMeasure_agree_Ico_of_represents` at clamp grade**
   (`SpectralTheorem.lean`). The gate on `prop-2026-08-12-009`'s remaining five
   links, and `SpectralTheorem` is the heaviest contaminated module left
   (26/92 and 18/92 for two different refuted axioms). **Read the proof for a
   lemma *about* `integralUnbounded` before pricing it** — the base rate for
   "this is a retype" is now 2 for 2 this run.
2. **`prop-2026-08-12-014`** — land `#closure_split` as a real instrument next
   to `#axiom_carriers`: string-addressed (two refuted axioms are `private`),
   fraction-ranked (the split itself fires 18/18), registry derived from the
   tree's own `*_yields_false` theorems.
3. **The indicator question** (open, below). Worth a probe before it is worth a
   plan.

### Previous predictions

- s830 predicted steps 2–3 as "EASY, ~40 lines net, the only risk is a prose
  line I have not found" — **held on the code, missed on the prose**: nine
  sites, not one, and two of them public.

### Predictions for next session

- `scalarMeasure_agree_Ico_of_represents` at clamp grade: MEDIUM, ~120 lines,
  but read first — could be far less.
- `#closure_split` as an instrument: EASY, ~120 lines, mostly the registry
  derivation from `*_yields_false`.

## Open questions

- **Does the indicator commutation transfer at Borel grade?** The obvious route
  is to approximate a window indicator by continuous symbols and pass
  `commutes_integralBoundedContinuous_of_fixed` to the limit. The obvious
  danger is that the limit needs precisely the convergence statement that was
  refuted. s820's clamp trick worked for the Laplace kernel because flattening
  below the spectrum is *free* where the spectral condition says there is no
  weight; a window indicator has no such empty region to hide its
  discontinuity in. Probe before planning.

---

## Sorry status changes

No sorry status changes. Five declarations removed, none of them sorrys.

Scanner: 7 open, 684 done (+0 this session)

Carrier count on the refuted `weighted_stepFun_L2_convergence`:
**75 → 70** this iteration; **84 → 70** across the run.

## Session audit (22 dimensions)

```
**16/22 PASS** | 6 warnings | 0 critical | 0 skipped
WARNING rows unchanged across s828-s831. Full build clean: 8680 jobs, 0 errors,
10424 declarations, all six build-gated linters pass.
```

Manual observation: this iteration removed five declarations and the
declaration count fell by five, which is the trivial check and it passed. The
non-trivial one is that the two-sided carrier gate had to shrink by exactly
five names or the build would have failed on a stale acknowledgement — it did,
and that is the mechanism that makes a deletion-heavy run safe to do quickly.

## Files modified

```
 PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean | ~150 -/+
 PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean    |   1 +-
 PhysProof/Analysis/UnboundedOperator/DiagonalCPTInstance.lean           |   1 +-
 PhysProof.lean                                                          |   5 -
 .proposals.json  (prop-2026-08-12-015 closed)
```

## Activity log highlights

- `strategy 831` — the last iteration of the run, scoped to steps 2–3.
- `milestone prop-2026-08-12-015` — complete; carrier gate 84 → 70 across the
  run; the most contaminated module in the tree is clean.
