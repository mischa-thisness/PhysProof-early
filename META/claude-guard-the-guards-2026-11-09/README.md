# Guarding the guards: evidence, 2026-11-09

Item 1 of the [honesty and validation menu](../claude-project/honesty-validation-lean436-2026-11-01.md),
done on Mischa's instruction of 2026-11-09 ("do what is best for the rest of the menu").
Toolchain Lean 4.36.0-rc2, Mathlib 9d581dff, base commit 768f3ac68.

## What changed

| Change | File |
|---|---|
| Table-free reverse walk over kernel constants, compared with `collectAxioms` for every scanned declaration; a missing, partial or disagreeing check makes the census not current | `scripts/axiom-closure-census.py` |
| Replay acknowledges only modules whose `replayFromImports` returned, collected from each worker | `scripts/EnvcheckCoverage.lean` |
| Four trust controls: `replay_rejects_bypass`, `replay_clean`, `replay_ack_detects_skip`, `table_drop_accounted` | `scripts/compiled-honesty-check.py`, `tests/compiled-honesty/{KernelBypass,TableDrop,TableDropUse}.lean` |
| After review (v2): the upstream libraries the walk skips are checked instead of trusted, unprintable names are counted and never printed, and the table-drop control requires a reproduced drop with an exact refusal | same files |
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

## Adversarial review and v2

An independent reviewer was given the diff, without these conclusions, and asked to make
the instruments pass when they should fail
([adversarial-review-findings.md](adversarial-review-findings.md)). It confirmed the edge
set matches `CollectAxioms.collect`, the drop is real on rc2 and absent on v4.29.0-rc6, and
the replay acknowledgements cannot be completed by a skipped module. It then built three
probes that the first version (`kernel-reverse-walk-v1`) passed as clean:

- a module named `Mathlib.Evil` (upstream root, project content) importing a project axiom;
- a `sorry` inside a fake `Batteries` module behind a dropped table entry;
- a declaration whose `«…»` name holds a tab and newlines and spells a forged `TABLE_CHECK`.

It also showed that `table_drop_accounted` counted surplus rows (walk blindness) as drops,
accepted any refusal reason, and would pass vacuously on a toolchain that no longer drops.

v2 refuses all three probes, each for its own reason
([review-probes-v2.json](review-probes-v2.json)). On the live tree (main at 768f3ac68, read
through `LEAN_PATH`), v2 finds no upstream axiom, no upstream `sorry`, no upstream-rooted
module importing outside the upstream roots, no unprintable name, and 0 mismatches over
69,731 declarations. The query takes 85 s against 23 s for v1, and nearly all of the
difference is the scan for `sorryAx` in upstream terms.

The controls were re-run with v2 ([compiled-honesty-runs-v2.json](compiled-honesty-runs-v2.json),
script [run-mutants.py](run-mutants.py)). The real run passes all 9 build cases, 5 semantic
controls and 4 trust controls, with 3 planted drops caught (`s11`, `s17`, `s22`). Three
planted faults each fail exactly their own control, and the other three controls still pass:

- census comparison silenced: `table_drop_accounted` fails;
- bypass made well-typed, so the build passes and replay accepts: `replay_rejects_bypass` fails
  (this exercises the replay-acceptance branch; the v1 evidence only reached a failed build);
- adapter reverted to its pre-2026-11-09 version: `replay_ack_detects_skip` fails.

The v1 evidence above (9 "drops", three controls) is kept as it was measured.

## Second review and v3

A second review of v2 used three lenses (walk soundness, the text channel and parser, the
controls), and each finding went to two skeptics told to refute it
([adversarial-review-2.json](adversarial-review-2.json)). Five findings survived, all
reproduced by both skeptics:

- **WS-1.** A project declaration named like an `Init` compiler-internal name (`Array.partition._redArg`)
  was attributed to `Init` by `getModuleIdxFor?`, so it was never scanned and never walked.
  A dropped carrier behind it passed the census as clean.
- **WS-2 and R1.** Loading extensions requires running imported initializers, so a project
  `initialize` could print a forged block, filter `TABLE_MISMATCH` lines out of stdout, or
  print a block and exit 0.
- **C1.** The controls passed `PHYSPROOF_ENVCHECK_WORKERS`, which `envcheck.sh` overwrites
  from `ENVCHECK_WORKERS`, so every replay ran at the Linux default of two workers. A
  one-worker loop that swallowed kernel errors passed every control.
- **C2.** As a result, the claims above and the v1 matrix in
  [replay-ack-mutants.json](replay-ack-mutants.json) say "workers 1" for runs that used two.
  That file is kept as measured, and it is wrong on that point.

Two cosmetic findings were also fixed: `str.splitlines()` splits on more characters than the
query banned, and a missing upstream list read as clean.

v3 (`kernel-reverse-walk-v3`) runs no imported code. It imports with extensions unloaded and
initializers disabled. It reads the axiom tables from the module data and answers each
declaration with a copy of Lean's `CollectAxioms.collect`. Constants are attributed through
each module's own constant list. On the live tree the copy matches Lean's `collectAxioms`
for all 69,731 declarations, pure and impure alike, and the query takes 88 s
([review-probes-v3.json](review-probes-v3.json)).

Every forgery and hiding probe from the second review is refused. The `initialize` probe
that forged a clean block is accepted, but truthfully: its code no longer runs, so the
census reports the theorem's axiom.

The controls now pass `ENVCHECK_WORKERS` and check the count each coverage receipt reports.
Every replay control runs at 1 and at 2 workers
([compiled-honesty-runs-v3.json](compiled-honesty-runs-v3.json)). The real run passes all
4 trust controls, with effective workers 1 and 2. Four planted faults fail their controls:

- census comparison silenced: `table_drop_accounted` fails;
- bypass made well-typed: `replay_rejects_bypass` fails;
- adapter reverted: `replay_ack_detects_skip` fails;
- one-worker loop dishonest: `replay_ack_detects_skip` and `replay_rejects_bypass` fail.

The corrected acknowledgement matrix ([replay-ack-mutants-v3.json](replay-ack-mutants-v3.json))
reports effective workers 1 and 2. With the skip-last mutant, the old adapter reads CLEAN at
both, and the new adapter fails at both.

## Third review and v4

A third review of v3, by the same method, reproduced eight findings
([adversarial-review-3.json](adversarial-review-3.json)). v4 (`kernel-reverse-walk-v4`) handles each:

- **RF-1.** A build-time `#eval` could push a second axiom-table record. Lean reads the last record
  and the census read the first. The census now reads the last, and refuses a module with more
  than one record or a table entry for a name the module does not declare.
- **RF-3 and AW-2.** A project module can re-declare an upstream theorem with a `sorry` or a project
  axiom as its proof. It was attributed upstream and never scanned. Its own body is now checked
  (`redeclared_impure`).
- **AW-1.** A project copy of an upstream axiom switched off the foreign-axiom check. The upstream
  checks now read each upstream module's own declarations.
- **RF-2 and AW-3.** Two false alarms are gone: unsafe axioms (`lcProof`) on the table side, and
  modules whose declarations are all private.
- **CC-1.** The coverage receipt's worker count was only the wrapper's input. The adapter now
  writes its own attestation (`.lake/envcheck-adapter-loop.json`): the count, the loop taken and
  which worker started each module. The controls read that.
- **CC-2.** At two workers only worker 1 ever met the planted bypass. The control now runs two
  placements, and the attestation shows workers 0 and 1 each rejecting it.

Results ([review-probes-v4.json](review-probes-v4.json),
[compiled-honesty-runs-v4.json](compiled-honesty-runs-v4.json)):

- Every attack probe that could be run is refused: 25 probe builds. Three more need a Mathlib
  build path and were not rerun as built; their two rebuilt variants are among the 25.
- The 8 accepted probes are the two false-alarm cases (unsafe axioms, all-private modules) and an
  honest control.
- On the live tree, v4 still matches Lean's `collectAxioms` for all 69,731 declarations. Every new
  field is zero or empty, and the query takes 83 s.
- The real control run passes. Four planted faults fail their controls:
  - comparison silenced: `table_drop_accounted`;
  - bypass well-typed: `replay_rejects_bypass`;
  - one-worker loop dishonest: `replay_ack_detects_skip` and `replay_rejects_bypass`;
  - adapter reverted to its pre-2026-11-09 version: all three replay controls, since it writes no
    attestation.

**Limit.** Code run at build time (`#eval`, `run_cmd`, or `initialize` doing IO) can rewrite any
file the census reads. Reading build outputs cannot defend against that; review of metaprograms
and kernel replay are the answer there.

**Not reviewed a fourth time.** Mischa asked on 2026-11-12 to conserve usage, so v4's checks are the
probes, mutants and tests above, not another independent round.

Corrections to earlier sections: the test evidence has 88 lines, not 89, and
`replay-ack-mutants.py` now writes `ack-mutants-v3.json`, the file committed here as
`replay-ack-mutants-v3.json`.

## For the integrator

The census script's bytes are part of the instrument binding, so after the merge the committed
`.axiom-closure-census.json` stops being current until it is regenerated with `make axiom-carriers-force`. Until then, consumers show unknown counts,
which is the intended fail-closed behaviour.
