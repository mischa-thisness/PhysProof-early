# Landed release preparation and admission handoff

This review binds exact commit
`4f5c5ada31397ffb2759011d7d7f790deed67be8`, tree
`409100a7c2e007c823b9c37a929dee7820c0921b`. It verifies adoption of the final
Codex worker `b13db2168dae2fd1f9dfebac738ba91e87a58b8d` and its owner wiring
proposal. It does not establish remote publication or production release
acceptance.

The release validator, tests, portable binding helper, census producer and
declaration producer are byte-identical to the reviewed worker. The landed
`verify-checkout.py`, `.build.yml`, `repo_state.py`, reproducibility guide and
20 wiring tests exactly match the owner proposal. The Makefile proof-evidence
recipes also match; other Makefile changes concern separately integrated
dashboard work. The 18 selected names and the 18 claim contracts match in order.

The correct consumer is `scripts/validate-proof-release.py`. There is no
`scripts/verify-proof-release.py` in this commit.

## Execution evidence and the count correction

The parent independently ran `make test-proof-evidence` at this source commit.
Its [receipt](../offline-controls-attempt-1/receipt.json) records exit 0 and
unchanged source hashes. This review checked every recorded source hash against
the exact committed Git blob and checked the retained output hash. The
[output](../offline-controls-attempt-1/output.log) contains seven successful
suites: **52 + 37 + 7 + 23 + 9 + 62 + 20 = 210 tests**.

Parent receipt SHA-256:
`d6fd4ced92bef565f7af1fc50bc3999e502b1d3f3f2f11f80fd025f0beac3ed1`.
Parent output SHA-256:
`4cd311da27de27ed9ca313f5f4daf43dc6df6abedaa42436c89e0ae2aa0eda6b`.

The earlier integration receipt at
`META/gemini-integrate-2026-11-01/receipt.json:53` says 42 validator tests and
190 total. The landed source actually has 62 validator tests, and the new parent
execution confirms 210 total. This is an additive correction, not a change to
the original receipt or evidence that its claimed execution was independently
reconstructed.

Final validator SHA-256:
`791784000352f0b26219c8e0a58ce4fb06245fc2674c1fce7a847e5f02ba5532`.
Validator test SHA-256:
`556bf8e7a63e3190872142218c76e5ec11a39c32a96ddce9cf46c9f23517d3e5`.
All other source and proposal hashes are in [review.json](review.json).

## Remaining acceptance conditions

1. **Publication admission is separate.** The reviewed production wiring has no
   invocation of `validate-proof-release.py`. It prepares evidence and explicitly
   returns `review_required` with `publication_admitted=false`. SourceHut's
   successful artifact transport is not a release decision. An actual accepted
   consumer result must become a required input to the publication owner.
2. **Preparation and admission use different cleanliness conditions.** Preparation
   refreshes tracked reports, including copying the measured census into the
   disposable checkout. Admission requires every tracked file to match exact
   HEAD and rejects untracked files reported by Git. After preserving the
   external outputs, the owner must review and restore only generated report
   changes in that disposable checkout. Do not reset the whole checkout or
   change proof sources, dependencies, measured artifacts or old receipts.
3. **The download archive is not a complete portable execution environment.** CI
   omits `.lake`; census admission still needs the corresponding live artifacts.
   Ordinary replay checks also compare recorded absolute module-part paths to
   the current checkout paths. Use the original disposable checkout and retain
   its artifacts for the first real admission. Admission at another path needs
   an explicit, separately tested relocation protocol; editing old receipts to
   fit a new path is not that protocol.
4. **Review and provenance are missing independent inputs.** The integrator must
   review the final candidate's exact contract report, selected-name/type and
   definition-cone bindings, execution records and actual public-clone history.
   Earlier semantic review cannot silently endorse new evidence hashes or a
   different commit. No attestation or provenance approval is generated here.

These are acceptance preconditions and fail-closed handoff limitations, not
evidence of a false positive in the landed validator. See
[FUTURE-ACCEPTANCE.md](FUTURE-ACCEPTANCE.md) for the exact proposed CLI recipe.
Do not start its heavy preparation stage with the reported 2.2 GB of free space;
space and scheduling must be resolved by the owner first.

## Reproducing this bounded review

From this worktree:

```sh
python3 -B META/release-acceptance-2026-11-01/admission-review/review-source.py
```

The command reads fixed Git objects and the existing parent receipt/log, computes
hashes and AST test counts, and validates only the argparse shape of the proposed
future command. It writes JSON to stdout. It does not import the full release
validator or run its validation, tests, builds, kernel checkers or networking.
[command-receipt.json](command-receipt.json) binds the actual review command,
script and output. [artifact-inventory.json](artifact-inventory.json) binds the
retained review files. The parent offline tests are distinct from production
build, replay, selected certification, semantic review and publication.
