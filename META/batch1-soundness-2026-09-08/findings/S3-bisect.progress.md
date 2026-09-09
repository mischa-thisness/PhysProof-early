# S3-bisect progress

## Step 1 — reproducer at HEAD: DONE
- HEAD a1d69174e. `lake env lean` on a verbatim copy: 0 errors, linter warnings only.
- Both `False` theorems close, each on exactly ONE project axiom + the pure trio.
- Countermodel lemmas `toReal_A3_1`, `e3_spec` are pure kernel.

## Step 2 — hypothesis form: DONE
- probes/S3-bisect-2.lean compiles clean (0 errors, 0 warnings after lint cleanup).
- Both `*_hypothesis_yields_false` are `[propext, Classical.choice, Quot.sound]`.
- No project axiom, no native_decide, no Lean.ofReduceBool.
- Consumers: no Lean proof consumes either wrapper (grep sweep).

## Step 3 — wrapper fate: DECIDED
- Literal option (a) (lift `hminors`) is VACUOUS -> forbidden. Kernel-proved.
- Replacement: `IsUnreducedTridiagonal`. Excludes countermodel (decide), non-vacuous (decide).
- Positive control: algorithm is correct on the tridiagonal witness (eval).
- => Recommend RESTATE (a'), not delete.

## Step 4 — consumers: DONE (see jsonl)

## Step 5 — deliverables written
- scratchpad/MODULE-TEXT-S3.lean          (compiled refutation section, module-ready)
- scratchpad/RESTATED-WRAPPERS-S3.lean    (predicate + restated wrappers + vacuity proof)
- scratchpad/refuted-axioms-entries-S3.json
- scratchpad/CONSUMER-EDITS-S3.md
Pending: probe 8 (module-context revalidation of the renamed text) queued behind another agent's build lock.

## FINAL — all probes green
- probe 8: module text compiles verbatim in module context, 0 errors 0 warnings.
- probe 9: restated wrappers elaborate (only the expected duplicate-name errors).
- Counts: done 647->645, axiom_discharged 77->75, open 9->11, tokens 38->40, axioms 156->154.
DONE.
