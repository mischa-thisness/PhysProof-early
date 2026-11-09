# Guarding the guards: evidence, 2026-11-09

Item 1 of the [honesty and validation menu](../claude-project/honesty-validation-lean436-2026-11-01.md),
done on Mischa's instruction of 2026-11-09 ("do what is best for the rest of the menu").
Toolchain Lean 4.36.0-rc2, Mathlib 9d581dff, base commit 768f3ac68.

## What changed

| Change | File |
|---|---|
| Table-free reverse walk over kernel constants, compared with `collectAxioms` for every scanned declaration; a missing, partial or disagreeing check makes the census not current | `scripts/axiom-closure-census.py` |
| Replay acknowledges only modules whose `replayFromImports` returned, collected from each worker | `scripts/EnvcheckCoverage.lean` |
| Three trust controls: `replay_rejects_bypass`, `replay_clean`, `table_drop_accounted` | `scripts/compiled-honesty-check.py`, `tests/compiled-honesty/{KernelBypass,TableDrop,TableDropUse}.lean` |
| `make honesty-self-test` also runs the twelve rigor-detector fixtures, so they gate `make integrity` | `Makefile` |
| Tests and docs | `tests/test-{compiled-honesty,honesty-evidence,axiom-census-cache}.py`, `tests/compiled-honesty/README.md`, `docs/RIGOR-DETECTORS.md` |

## Evidence

**Census cross-check on the live tree** ([census-table-check.json](census-table-check.json)).
69,731 declarations compared over 73,433 project constants and 132 seeds, 0 mismatches, no
foreign axioms. The census took 44 s against 20 s for the old script on the same build;
the scanned, pure and impure counts are identical.

**Compiled controls** ([compiled-honesty-runs.json](compiled-honesty-runs.json)). The real run
passes all 9 build cases, 5 semantic controls and 3 trust controls. The table-drop fixture
reproduces the upstream drop (leanprover/lean4#15226) on this toolchain: the census caught 9
dropped entries (`V11`, `V17`, `V22`, their constructor-index entries, and `s11`, `s17`,
`s22`). Two mutants each fail exactly the control aimed at them:

- census cross-check disabled: `table_drop_accounted` fails (0 drops caught), everything else passes;
- planted bypass removed from `KernelBypass.lean`: `replay_rejects_bypass` fails, everything else passes.

The bypass fixture builds, and its `assert_pure_kernel` passes. The real `envcheck.sh` then rejects
it with the kernel's own message ([replay-rejection-excerpt.txt](replay-rejection-excerpt.txt)).

**Replay acknowledgement mutants** ([replay-ack-mutants.json](replay-ack-mutants.json),
script [replay-ack-mutants.py](replay-ack-mutants.py), run beside a three-module fixture package
and the old and new adapter sources, which are not committed). The mutant's replay loop skips the last
module. With the old adapter, `envcheck.sh` reports CLEAN at 1 and 2 workers. With the new one it
fails at both, with "replay acknowledgements did not match the exact module census". Unmutated,
both adapters report CLEAN.

**Test suite** ([make-test-lines.tsv](make-test-lines.tsv), exit code then command). The
prerequisites (`test-bound-widening`, `honesty-self-test` with the rigor fixtures, and
`test-proof-evidence`) pass. The suite has 89 lines, and each was run on its own. Seven fail, all
in files this change does not touch:

- `tests/test-doc-freshness-selftest.py` hard-codes 23 papers, but there are 24 since the
  cluster-area-law paper;
- `make test-dashboard` fails because `build-glossary.py --check` finds source-review fingerprint
  drift from `Soundness.lean`;
- five browser tests fail because puppeteer finds no Chrome 131 (`svg-style-isolation`,
  `spa-header-browser`, `spa-a11y-browser`, `import-overlay-regression`) or because of a UI
  assertion (`session-continuity-browser`).

## For the integrator

The census script's bytes are part of the instrument binding, so after the merge the committed
`.axiom-closure-census.json` stops being current until it is regenerated with `make axiom-carriers-force`. Until then, consumers show unknown counts,
which is the intended fail-closed behaviour.
