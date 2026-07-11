# Honesty fraud corpus

Planted-fraud Lean fixtures used to verify the honesty detectors actually catch
what they claim to catch. The corpus is the unit-test surface for:

- `scripts/detect-conditional-form.py`
- `scripts/detect-axiom-discharge.py`
- `scripts/detect-exfalso-vacuous.py` (incl. per-finding **severity** assertion)
- `scripts/detect-vacuous.py`
- `scripts/detect-unused-hypothesis.py`
- `scripts/detect-totalised-operator-axiom.py`
- `scripts/tautology-audit.py`

Run `make honesty-self-test` to execute the suite. The runner
(`scripts/test-honesty-detectors.py`) invokes each detector with
`--root tests/honesty-fraud-corpus` and asserts that every fixture
flagged with a `CORPUS-` tag in its docstring is in fact reported by
the matching detector — and that every fixture marked `CORPUS-CLEAN`
is *not* reported.

Without this gate, a future regression in a detector (e.g. a regex that
silently stops matching `by exfalso`) would only be discovered the next
time fraud was committed. With it, the failure surfaces immediately at
session-end.

## Fixture conventions

Each fixture file is named `<class>_fixture.lean` and contains:

- One or more positive examples tagged `-- CORPUS-<CLASS>` in a comment
  on the line of the declaration.
- Zero or more negative controls tagged `-- CORPUS-CLEAN` that the
  matching detector must NOT flag.

The fixtures do not need to compile under `lake build` — the detectors
are static text scanners. The `tests/honesty-fraud-corpus/` directory
is excluded from `lakefile.lean`'s build target by being outside of
`PhysProof/`.

## Adding a new fraud class

1. Add a fixture file with positive + negative examples.
2. Add an entry to `scripts/test-honesty-detectors.py`'s `CORPUS_MANIFEST`
   listing expected positive and negative declaration names.
3. Run `make honesty-self-test` to confirm the new class is caught.

## s711 additions

- `scripts/detect-degenerate-witness.py` — degenerate-witness escapes
  (fixture: `degenerate_witness_fixture.lean` + JSON corpus companions
  `degenerate_witness_test_registry.json` / `degenerate_witness_test_sorrydb.json`,
  auto-picked under `--root`).
- `scripts/lint-name-claim.py` — name-vs-statement contradiction (the hb-428
  m87 class; fixture: `name_claim_fixture.lean`).
- `scripts/trust-factor.py` — `trust-factor-fixture/` is a synthetic-INPUTS
  fixture (JSON reports + one planted .lean), not a corpus-tag fixture: the
  runner pins four exact composite scores (100/15/60/0) instead of name sets.
  Its .lean content was verified not to perturb the other detectors.
