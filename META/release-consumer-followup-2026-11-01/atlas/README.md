# Atlas: validate the evidence consumed after freshness checks

Base: signed reviewed predecessor `9ab92ddc5895c5df0318234e5b35d7b73053e023`.
Task/worktree: `release-consumer-followup-2026-11-01`. This lane owns only
`scripts/build-proof-atlas.py`, `tests/test-atlas-freshness.py`, and this evidence
directory. The parent owns integration; the warrant detector belongs to the
parallel lane.

Stage 1 accepted a census and set `A.census_current = True`. Stage 6 reloaded
the census files but reused that flag, so replacing either file or changing
source/artifact inputs after stage 1 could escape validation. A malformed
replacement could even assign kernel-pure status to an unmeasured declaration.

Both stages now require the strict census API. Stage 1 records a digest of the
accepted pair objects and clears any token from a previous stage-1 attempt.
Stage 6 revalidates the exact objects it consumes, compares their digest to
stage 1, and aborts normal pipeline flow with exit 3 if either pair identity or
source/artifact binding changed. It records the unverified reason and clears
the current flag before aborting. This prevents stage 10 from emitting payload
or cache identity under the earlier `inputs.sha`; the normal finally block
can still retain the diagnostic report.

Standalone stage 6, without a stage-1 acceptance token, can describe missing
evidence as UNCENSUSED. It never trusts an arbitrary `census_current=True` flag.
Unavailable current census counts are null in that diagnostic path. Current
counts and normal refresh-before-cache behavior remain unchanged. The producer
version changes from 1.2.0 to 1.2.1 so previous pipeline cache identities are
invalidated once; current unchanged evidence still yields a cache hit.

## Reproduction and tests

`baseline-receipt.json` binds the original producer and its eight passing tests.
`before-transition-controls.log` retains the first added real two-stage controls:
ten tests exposed fourteen assertion failures and two schema errors, including
subtests. That initial run is preserved, but its intermediate test-source bytes
are not independently frozen; the final exact replay below supplies that binding.

`replay-baseline.py` executes the complete retained baseline producer against
the retained final test source. Run:

```sh
python3 META/release-consumer-followup-2026-11-01/atlas/replay-baseline.py
```

The expected exit is 1: the old producer fails with seventeen assertion
failures and two schema errors across twenty-one tests, including subtests.
`baseline-producer.py.txt`, `final-controls-for-baseline.py.txt` and their hashes
are retained. This is a complete-module replay, not a function extracted into
artificial globals.

The corrected producer passes all twenty-one controls. Positive cases use the
actual content-binding/status API with temporary Git repositories, explicitly
synthetic compiler artifact bytes and synthetic toolchain discovery. No strict
evaluator is stubbed to return current in the two-stage controls. Separate
small routing fixtures still mock refresh subprocesses to test orchestration.

The transition controls cover an unbound replacement, an independently valid
but different pair, byte-identical replacement, missing and malformed census
or sibling, same-mtime source/artifact changes, missing/failed strict API,
standalone uncensused diagnostics, cache reuse and old-version invalidation.

`final-receipt.json` binds source, tests, commands and logs. Validation is:

- Atlas freshness: 21/21.
- Bundle identity: 4/4.
- Publication contract: 27/27.
- Local deployment/readback shell fixture: exit 0, no deployment.
- Python syntax compilation and scoped `git diff --check`: passed.

This is 52 Python tests plus the shell fixture. The parallel reviewer inspected
the frozen producer/test hashes and found no blocker. The separate
`warrant-cross-review.json` records this lane's bounded read-only peer review;
it does not claim a rerun of the peer's tests.

## Evidence limits

These controls do not invoke Lean, regenerate a canonical census, run external
kernels, publish data, mutate the registry or mailbox, or commit source. Stages
1 and 6 run directly; intermediate compiler parsing/layout is not exercised by
the synthetic transition fixture. The patch closes the named handoff boundary;
it is not a redesign into a transactional whole-pipeline filesystem snapshot.
A current census observation remains distinct from source-to-artifact replay
and exact selected-kernel release acceptance.
