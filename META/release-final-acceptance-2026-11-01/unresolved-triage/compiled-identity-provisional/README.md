# Matrix compactness: provisional identity diagnosis

This additive record narrows the unresolved MatrixLieGroup case without changing
source, catalogue entries, classifications, counts, or the active acceptance run.
It is not a new gate. The preceding five-row triage remains unchanged.

The existing metadata in the in-progress anonymous clone at exact
`a45df3cc18b83246bf5fa7a4647ba3ddd7583acd` contains
`PhysProof.SpecialUnitaryGroup.instCompactSpace`, with range
`[414, 0, 447, 48, 419, 0, 419, 8]`. Its declaration covers catalogue line420.
The anonymous name range points to the `instance` keyword itself, columns0–8 on
that line. Source and both resolver instruments match the exact committed bytes;
source/artifact/instrument hashes are unchanged across the bounded observation.

`_honesty_binding.resolve_entry` constructs its instance-header check from the
prefix **before the name range**: `[:span[5]]`. Here `span[5]` is zero, so the
prefix is empty and the anchored `instance` regex fails. Evaluating that exact
predicate against this real artifact reproduces the rejection mechanism. Using
the range through the keyword ends at `instance` and passes the same regex; this
is a diagnostic contrast, not an implemented or approved fix.

A future owner can review a range-aware anonymous-instance check with this actual
span as its regression fixture. It must retain content binding, module identity,
the relevant declaration range, and uniqueness. Fuzzy names or nearest-line
matching are unnecessary. The old report-producing artifact was not available,
so this record identifies the concrete mechanism on the fresh artifact rather
than asserting the unavailable earlier artifact had identical bytes.

No census membership was invented and `resolve_entry` was not called with a
fabricated pure map. No axiom closure or purity is inferred from `.ilean` metadata.
The full build was still reported in progress when this bounded continuation was
assigned. Its eventual exit/receipt and the real census remain separate evidence.

Capture command, run from the owned final-acceptance worktree:

```sh
python3 META/release-final-acceptance-2026-11-01/unresolved-triage/compiled-identity-provisional/capture.py
```

The capture only reads the clone and fixed Git objects, and creates evidence in
this directory. Output files are create-only. It retains the exact `.ilean` bytes,
the evaluated source-header expression, before/after hashes, and an explicit
provisional receipt. It invokes no build, replay, census, registry or mailbox.
