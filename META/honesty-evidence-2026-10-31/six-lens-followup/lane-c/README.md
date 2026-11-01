# Lane C: release-admission followup

The four validator defects numbered 16–19 in Claude's 42-entry survivor list
were independently reproduced on `f18d00115603592a5d23ff82bf362d40da826ff4`
and corrected. The final local validation passed all 62 tests. This is
implementation and bounded fixture evidence, not a production release receipt,
fresh Lean build, kernel replay, or authenticated execution attestation.

The source audit input was
`/home/mischa/projects/PhysProof-scratch/claude-review-honesty-2026-11-01/six-lens-survivors.json`.
Numbers below are its one-based entry numbers. All earlier sealed attempts are
retained. `validation-revision-2/validation-receipt.json` is the final instrument
binding; the first `validation-receipt.json` remains a record of the preceding
helper revision.

| Finding | Reproduction and disposition |
| --- | --- |
| 16 | The old validator accepted an ignored alternative selected manifest. The selected manifest must now be a committed regular file in the byte-checked release snapshot. |
| 17 | The old validator accepted a replaced export command record and log after review. Both retained command records must now equal the exact `build` and `export` rows in the reviewed snapshot, including their log hashes and working directory. The working directory is checked against the retained compiled-input root. |
| 18 | An evidence bundle containing the release checkout was accepted. Both containment directions and equality are now rejected. |
| 19 | An ambient `BASH_ENV` hook executed in the old validator. Every validator subprocess now receives a minimal environment. The census uses the explicit, already hash-checked toolchain prefix. The fingerprint wrapper uses a small positional-argument selector supporting exactly `elan which lean`; other requests fail. No ambient elan resolution occurs. |
| 23 | The producer already rejected inconsistent export headers, footer counts, and foreign owning modules. Three new admission tests refresh outer hashes and review bindings, then verify rejection at these reader checks. This repairs a test gap rather than claiming that the original parser accepted these malformed exports. |
| 15 and 32 | Integration prerequisite, not waived: the old `f18d0011` envcheck wrapper lacks the fingerprint API. Exact wrapper bytes from accepted Gemini commit `eec1b41d584939991471d2bfcc40d119d7af1134` pass the read-only fingerprint control with the explicit selector and hostile ambient variables. The publication owner must integrate that compatible API and produce current source-bound replay receipts with the required fields. This lane does not claim that integration or a real replay occurred. |

Lane B's declaration producer now records `snapshot.export` as the exact command
result, parallel to `snapshot.build`. Historical snapshots without that binding
are still retained as historical evidence and fail current admission. The
publication owner must regenerate them rather than edit old receipts.

Lane A's portable census binding is used for content comparison. A content-bound
observation may survive a metadata-only commit, but admission still independently
checks the exact commit, tree, actual source bytes, pins, selected private rebuild,
and final snapshots. A new real-Git fixture demonstrates that a census can remain
current while an old release source snapshot is rejected. Portable observation
does not establish source-to-artifact correspondence.

The explicit environment removes inherited shell hooks, PATH overrides, Git
configuration environment, and Lean/elan selectors. `/usr/bin`, `/bin`, the host
Python interpreter and libraries, and the reviewed wrapper remain trusted. This
is not an operating-system sandbox. Hash consistency and fixture acceptance do
not authenticate a producer's execution or establish mathematical or empirical
truth; the separate review and trusted-execution boundaries remain in force.

## Evidence and commands

Final validator SHA-256:
`791784000352f0b26219c8e0a58ce4fb06245fc2674c1fce7a847e5f02ba5532`.
Final test SHA-256:
`556bf8e7a63e3190872142218c76e5ec11a39c32a96ddce9cf46c9f23517d3e5`.
Final receipt SHA-256:
`ae8b7cdbdd2209cfed31d6c2ea6ff11ee6d2a1a1c1c147bb7076e83193cf2fbf`.
The receipt records all command arguments, working directories, source hashes
before and after, exit codes and log hashes. Its test log reports `Ran 62 tests`
and `OK`; syntax parsing and source whitespace checks also passed.

From the claimed worker checkout, the bounded unit command is:

```sh
python3 -B tests/test-validate-proof-release.py -v
```

The following commands reproduce the local probes into a NEW output directory.
They refuse to replace existing result JSON. The fixtures use small private
temporary repositories and fabricated receipts; no compiler or kernel is run.

```sh
mkdir META/honesty-evidence-2026-10-31/six-lens-followup/lane-c/recheck
python3 -B META/honesty-evidence-2026-10-31/six-lens-followup/lane-c/reproduce-validator-findings.py \
  --source-root /home/mischa/.codex/worktrees/honesty-evidence-2026-10-31/PhysProof \
  --output META/honesty-evidence-2026-10-31/six-lens-followup/lane-c/recheck/probes.json
python3 -B META/honesty-evidence-2026-10-31/six-lens-followup/lane-c/check-envcheck-integration.py \
  --output META/honesty-evidence-2026-10-31/six-lens-followup/lane-c/recheck/envcheck-integration.json
```

`baseline-command.json` records extraction of the exact old Git objects and the
baseline probe command. `baseline-probes.json` shows all four old defects:
findings 16–18 were admitted and the finding-19 hook ran. The final
`validation-revision-2/after-probes.json` shows 16–18 rejected for their intended
reasons; a valid release fixture remains admitted with the hostile ambient hook
ignored. `validation-revision-2/envcheck-integration.json` retains both actual
wrapper API calls: old wrapper exit 2 and accepted dependency exit 0. Its positive
release result is explicitly synthetic.

Lane A independently reviewed the explicit-prefix/environment and portable-binding
boundary and ran four relevant controls; see
`../lane-a/c-api-boundary-review.md` and its JSON (SHA-256
`e09952a10250dfa34cb62bba149d91bcf07dda72899625fe9ea027f60a982567`).
Lane B reviewed the command-record and raw-export admission changes and reported
no blocker through the agent channel. Neither review upgrades the fixture results
to production execution evidence.

The final integrator owns wiring, regenerated receipts, exact-candidate semantic
review binding, and publication. No main checkout, foreign worktree, historical
receipt, registry entry, or publication state was changed by this lane.
