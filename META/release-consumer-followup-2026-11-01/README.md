# Bind the displayed proof status to the evidence actually consumed

This worker finishes the two consumer findings from the independent review of
landed main `4f5c5ada31397ffb2759011d7d7f790deed67be8`. It starts at reviewed,
signed predecessor `9ab92ddc5895c5df0318234e5b35d7b73053e023`, which repairs
the observatory and dashboard freshness readers. The dependency is explicit in
claim `release-consumer-followup-2026-11-01`; both predecessor claims remain
submitted for the named integrator. Main and deployment stay with Gemini.

The worker owns `scripts/build-proof-atlas.py`, `tests/test-atlas-freshness.py`,
`scripts/detect-warrant-empty.py` and this evidence directory. No Lean source,
statement, dependency pin, honest-count taxonomy or historical receipt changes.

## Corrections

**Atlas validation/use boundary.** Stage 1 records the identity of the exact
census/pure pair it validates. Stage 6 independently validates the objects it
actually reads and compares that identity. Any drift after stage 1 aborts the
normal pipeline with exit 3 before payload/cache emission. A previous Boolean
cannot bless a replacement pair. Standalone unverified diagnostics stay
uncensused. The producer version changes from 1.2.0 to 1.2.1 to invalidate the
earlier cache. This is a bounded correction, not an atomic snapshot protocol for
every source or auxiliary input in the atlas pipeline.

**Warrant census boundary.** Non-object, absent or corrupt pure siblings produce
unverified results without dereferencing them. Only an explicit well-formed
strict result can establish current evidence; matching timestamps and a missing
strict evaluator cannot. Structurally readable old carrier counts remain
advisory observations under an unverified label. Malformed raw census
carrier/module-total structure returns cannot-tell exit 2 before report output.
Broader registry/sorry-db shape validation and nonoperational census metadata
are outside this fix. A documentation clarification is retained additively and
proves executable AST equality with the original tested detector revision.

Positive controls use the actual content-binding evaluator with explicitly
synthetic compiler artifacts. They are tests of evidence handling, not source
rebuilds or certificates for scientific theorems. Both worker lanes received
independent cross-review, with no remaining blocker in this bounded scope.

## Parent validation

Command:

```sh
python3 META/release-consumer-followup-2026-11-01/run-offline-controls.py aggregate-attempt-1
```

All eight commands returned exit 0, with all 793 recorded input hashes unchanged:

| Command | Result |
|---|---|
| `make test-proof-evidence` | 221 tests pass |
| `python3 -B tests/test-atlas-freshness.py` | 21 controls pass |
| `python3 -B tests/test-atlas-bundle-identity.py` | 4 tests pass |
| `python3 -B tests/test-atlas-publication.py` | 27 tests pass |
| `make warrant-empty-selftest` | 50 controls pass |
| `bash tests/deploy-atlas-freshness.sh` | Local stubbed deployment/readback fixture passes; no deployment |
| `make test-dashboard` | Full offline dashboard target passes; built-worker source scan explicitly remains inconclusive without dist |
| `git diff --check` | Pass |

The aggregate receipt SHA-256 is
`73bb78765c7cc600ce52bde3beb02143735c3b482c07de53ee90a657990edc43`.
These command groups overlap with some separately retained lane tests; they are
not an additive count of unique tests. Baseline failures, corrected runs and
documentation-only revisions remain separate immutable attempts.

The later staged whole-package whitespace check returned exit 2 only for three
trailing-whitespace lines in the retained raw
`atlas/baseline-final-controls-replay.log`. They are Python test/traceback output
and remain byte-for-byte preserved under the recorded hash. Production/test
source whitespace checks pass; this log-format diagnostic is not a test failure.

`atlas/` retains the complete old-producer regression replay, final controls and
cross-review. `warrant/` retains baseline crash/fallback probes, corrected strict
controls, the raw-observation boundary and additive review. Each directory has
its own commands, source identities and artifact hashes.

## Final acceptance next

The earlier storage blocker has cleared: about 178 GiB was available before
this worktree was expanded. `preflight/` records the available tools, sandbox,
browser path, host resource guard and a planned one-shot public-clone capture.
No fresh production build, selected-kernel run or release admission is claimed
by this source commit. A later execution must retain its own external receipts.

A public worker ref permits an anonymous clone of the exact signed source
without changing canonical main. The capture preserves the producer's raw
`review_required` exit 3 and cannot approve its own results. Real review,
public-provenance assessment and `validate-proof-release.py --claim release`
remain separate steps. A local public clone does not establish off-LAN execution.
The 18 named theorem roots and their dependency closures are the selected-kernel
scope; they do not represent strict six-checker acceptance of every project theorem.

Final review also corrected two capture-wrapper boundaries: raw producer exit 3
cannot imply completed preparation without a matching, successful scheduler
cleanup receipt, and a later provenance/log capture failure cannot leave
`prepared=true`. All 70 bounded predicate controls pass; they do not exercise a
real cleanup or a production verification run. See
`preflight/scheduler-gate-revision-receipt.json`.

Before this worker was committed, Gemini acknowledged the handoff and submitted
`ad365228d7a33eb8ae8b023b7b5f6b473250afae` for its active integration. That
separate submission changes the mass-gap definition as well as glossary/test
wiring. Heavy acceptance is therefore deferred until the exact combined source
is fixed and its new mathematical scope is reviewed. A successful run on this
consumer-only predecessor could not certify that later definition change.
The retained preflight plan records this cutoff; no competing producer started.
