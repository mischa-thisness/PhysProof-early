# OrthogonalizingEvolution — probe outputs (s904 re-run, unit MathLibDebt)

All run via `lake env lean` from the worktree root (base 1d9f0570f; target
`PhysProof.Axioms.MathLibDebt` built green first, 2548 jobs, 0 error lines).

## Probe A — five direct attempts (verbatim, lint noise stripped)

    OE_ProbeA.lean:15:15: error: `exact?` could not close the goal.   -- attempt 1: E=τ=1, field `arises`
    OE_ProbeA.lean:23:62: error: `exact?` could not close the goal.   -- attempt 2: E=1, τ=πℏ/2 (saturating); trivial|decide|simp|assumption all fell through
    OE_ProbeA.lean:35:6:  error: `exact?` could not close the goal.   -- attempt 3: E=8.2e-14 J, τ=1e-20 s; by_cases negative branch
    OE_ProbeA.lean:38:75: error: `exact?` could not close the goal.   -- attempt 4: Nonempty OrthogonalizingEvolution; infer_instance fell through
    OE_ProbeA.lean:49:6:  error: `exact?` could not close the goal.   -- attempt 5: IsEmpty; nlinarith + tripwire route fell through

Every numeric/positivity field closes; ONLY `arises : ArisesFromOrthogonalizingEvolution E τ`
(or its negation) is ever left open.

## Probe B — two-model demonstration (0 errors; kernel-checked)

    'modelI_nonempty' depends on axioms: [propext, Classical.choice, Quot.sound]
    'modelI_ML'       depends on axioms: [propext, Classical.choice, Quot.sound]
    'modelII_isEmpty' depends on axioms: [propext, Classical.choice, Quot.sound]
    'modelII_ML'      depends on axioms: [propext, Classical.choice, Quot.sound]

Model I  (A := E·τ ≥ πℏ/2): replica INHABITED, ML statement TRUE.
Model II (A := False):      replica EMPTY,     ML statement TRUE (vacuously).
Tripwire `margolus_levitin_bare_positivity_yields_false` fires in both (A-independent).
Replica ↔ real structure conversions both typecheck (same field signature).

=> relative to consistency of the ambient theory, neither `Nonempty` nor `IsEmpty`
   `OrthogonalizingEvolution` is derivable: INDEPENDENT of the current axiom set.
   (Meta-level conclusion; the two models themselves are kernel-checked.)

## Probe C — environment-wide producer scan over `import PhysProof` (425 modules + Mathlib)

    Constants whose type CONCLUDES ArisesFromOrthogonalizingEvolution _ _: [PhysProof.Axioms.OrthogonalizingEvolution.arises]
    Constants whose type CONCLUDES OrthogonalizingEvolution (structure producers): [PhysProof.Axioms.OrthogonalizingEvolution.mk._flat_ctor, PhysProof.Axioms.OrthogonalizingEvolution.mk]
    Constants mentioning the predicate in their type: 10
    Constants mentioning the structure in their type: 27

=> the only "producer" of the predicate is the structure's own projection (circular);
   the only producers of the structure are its own constructors. Zero named or
   anonymous witnesses anywhere in the compiled tree (the census is blind to
   anonymous ones; this scan is not).

## Prior verdict (same session)

Commit f057f59e1 (`META/witness-census-s904/verdicts.jsonl`, chunk c06) already
classified this structure UNDECIDED BY DESIGN from two probes. This re-run
re-derives that verdict by execution with three additional instruments
(three witness choices, the kernel-checked two-model argument, and the
compiled-environment scan) and confirms it.
