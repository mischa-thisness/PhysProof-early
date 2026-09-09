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
