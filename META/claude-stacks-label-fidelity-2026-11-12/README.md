# Stacks label fidelity: second review pass and Measurement (2026-11-12)

Claude Code worker (Fable 5.2). Task `claude-stacks-label-fidelity-2026-11-12`, branch `claude/funny-kare-2b278c`, base `768f3ac68`. No session number was assigned; builds ran with `LAKE_NO_EMIT=1`.

## What this submission contains

| Path | Content |
|---|---|
| `PhysProof/Validation/StacksLabelFidelityTest.lean` | New Validation module: 8 Measurement records, 12 theorems, 1 TestablePrediction |
| `docs/UPSTREAM-STRATEGY.md` | One table row and a section on AI-drafted peer libraries |
| `META/claude-project/stacks-integration-decision-2026-11-12.md` | Decision record: what was decided, on whose authority |
| `two-pass-summary.json` | Per-item verdicts of both passes, agreement table, Cohen's kappa, Wilson intervals |
| `pass2-verdicts.json` | The four second-pass reviewers' full records, with file and line evidence |
| `pass2-batches.json`, `prompts/pass2-workflow.js` | The partition and the exact reviewer prompt |
| `pinned-tag-locations.json` | File, line range and sha256 of each source passage in the Stacks Project at `a5811b23` (no text) |
| `tools/extract_tags.py` | Extractor for those passages |
| `stacks-tier-sizes.txt` | The line-count command and its output |
| `build-receipt.txt` | Targeted wrapper build: exit 0 |
| `phantom-axiom-check.json` | Read-only run of the current and the rewritten axiom-discharge scanner on the same tree: 54 against 53 findings, the one difference being the phantom `contagion.` axiom |

The first pass, the sample and the sampler are in `META/claude-project/stacks-integration-independent-2026-11-07/`.

## Result

- Unreviewed tier (StacksFrontier), 24 items: both passes judge 5 labels to overstate their scope (0C65, 057U, 05PR, 00M4, 01DR). Pass 2 adds 0E2M. Agreement 23 of 24, Cohen's kappa 15/17.
- Reviewed tier (StacksCore), 8 items: neither pass flags any.
- Both passes judged all 32 statements sound. Pass 2 returned no "undetermined" verdict; 13 of its 24 Frontier verdicts are high confidence and 11 medium.

## Validation run

| Check | Result |
|---|---|
| `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Validation.StacksLabelFidelityTest` | exit 0, 18,193 jobs; all 12 `assert_pure_kernel` guards pass |
| `detect-conditional-form.py`, `detect-axiom-discharge.py`, `detect-exfalso-vacuous.py`, `detect-unused-hypothesis.py`, `detect-vacuous.py` with `--root` on a copy of the file | 0 findings each; 12 theorems seen |
| `dashboard-yaml-lint.sh` | 0 errors |
| `plg_lib.validate_plg` on the PLAIN block | valid, confidence 80 |
| `@experiment` block | 8 rows parse; each value lies in its stated bound; each `lean_def` exists |
| `generate-validation-omnibus.py --check` | **drift, as expected**: the two new registered-shape theorems are not in the generated registry yet |

Not run: the full build, `make integrity`, `make test` and the dashboard smoke test. The module is not imported by `PhysProof.lean` yet, so the root build and the root `#lint` have not seen it, and a name clash would surface only there (a grep finds no existing `stacksFidelity` name).

## Requests to the integrator

1. Add `import PhysProof.Validation.StacksLabelFidelityTest` to `PhysProof.lean`.
2. Run `make omnibus`, then the benchmark and validation store regeneration. This adds 8 benchmark rows, 1 Validation file, 1 dashboard node, 1 registered prediction and 1 band claim, so several public counts rise.
3. The new rows have no seat review bound to them yet.

## Limits

- Both passes are AI reviewers of one model family. No mathematician checked an item.
- Both passes read the same 32 items, so agreement measures reviewer reliability, not sampling error.
- Pass 1 verdicts were mapped to the one rule after the fact by the plan's author. Pass 2 reviewers applied it blind.
- Tagged definitions and `add_to_stacks` registrations were not sampled.
- Nothing from Stacks was compiled. "Kernel-accepted" is Axiom Math's claim.
- Reading record: the core documents and eight of the nine manuals routed for a proof task on a `Validation/` path were read in full. `docs/YANG-MILLS-CONSTRUCTION.md` was not, on Mischa's 2026-11-12 instruction to save tokens; the file has no Yang–Mills content.
