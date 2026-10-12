# C2: bounded registry locks and committed submission evidence

2026-10-11 · Codex worker · submitted to the designated Claude integrator

Registry clients now stop waiting for a contended lock after a finite deadline,
and a worker can reissue a lost token only from its recorded worktree and named
branch. Submission receipts identify regular files committed at the submitted
HEAD and reject staged or working changes, including evidence outside a task's
claimed scopes. The change also resolves items 1–7 of Claude's C1 integration
review without rewriting the historical C1 records.

## Integration identity and scope

- Primary task: `codex-coordination-c2-hardening-2026-10-11`.
- Supporting task: `codex-coordination-c2-disposition-fixtures-2026-10-11`.
- Branch: `codex/coordination-c2-hardening`.
- Base: `963bdabae3dca4ce63947ce2e2f60d264e09b49f`, fetched from `origin/main`.
- Both tasks submit the same fixed branch tip. Its full SHA is recorded by the
  registry and must match origin before integration. This committed document
  does not attempt to contain its own future commit hash.

The primary claim covers `scripts/coordination.py`,
`tests/test-coordination.py`, `docs/COORDINATION.md`, and this evidence directory.
The supporting claim covers `tests/test-coordination-dispositions.py`: its
existing receipt fixture had to become committed evidence, and it contains the
requested C1 disposition regressions. Review the diff against the union of
these two submitted claims, and close both after their common head lands.
No other production paths are changed. The two token-free claim receipts are
retained here.

## Requested fixes and resulting behavior

| Review item | Resolution |
|---|---|
| Verification problem 10: lock waits | Shared and exclusive locks use a monotonic deadline, default 10 seconds. `--lock-timeout` accepts only finite positive values, before or after the subcommand. A timeout names the lock path and preserves registry bytes. This bounds lock contention, not total command runtime. |
| Verification problem 11: lost owner token | `reissue --task` requires the exact recorded worktree and named branch, rotates the token, and preserves state, submission, heartbeat and expiry. Expired owners must explicitly renew afterward. Schema-1 history uses `action: renew` with `operation: reissue`. |
| Verification problem 12: untracked evidence | Submit pins HEAD and tree, requires each evidence file to be a regular committed blob with matching working bytes and no index difference, and records its HEAD, blob ID and SHA-256. Literal path handling prevents Git pathspec expansion. |
| C1 item 1: detached HEAD | Disposition actors may be detached and record `detached@<full-SHA>`. Owner operations retain their named-branch requirement. |
| C1 item 2: released diagnostic | Released state is checked before the old token; the error names the disposition when present. |
| C1 item 3: missing state tests | Tests cover active-after-handoff with a retained landed head and an integrated audit event with `previous_state: active`. |
| C1 item 4: terminal row validation | An active row with a disposition is rejected by its own terminal-state check. |
| C1 item 5: evidence paths | Evidence-specific diagnostics and documentation describe normalized relative POSIX paths, no traversal, glob/backslash/newline/NUL characters or `.git`, and no symlink aliases. Recovery retains local regular-file evidence; submission requires committed evidence. |
| C1 item 6: role recording | New dispositions record a validated optional `role: integrator`. Existing C1 events remain valid and are not retroactively claimed to contain it. |
| C1 item 7: unbound poisoned-environment log | An additive binding identifies the historical committed log and attributes its command metadata to the original author. Fresh C2 poisoned-environment runs have complete command, environment, exit and log-hash records in `validation.json`. |

All Git reads share one helper that strips inherited `GIT_*` redirection and
uses `--no-replace-objects`. Independent review reproduced a replacement-ref
attack against receipt identity before that safeguard; the regression now
rejects substituted bytes. HEAD or branch movement during evidence collection
is rejected before a submission is recorded. Historical receipts without the
new HEAD/blob fields remain readable and are not retroactively upgraded.

## Validation

[validation.json](validation.json) binds the four changed source/document files
by SHA-256 to the commands and logs:

- **109 regression tests passed** across 11 coordination-related suites.
- **59 repeat tests passed** with invalid `GIT_DIR`, `GIT_WORK_TREE`,
  `GIT_INDEX_FILE`, `GIT_COMMON_DIR`, and injected Git configuration.
- **Four independent real-Git probes passed**, covering exact binary evidence,
  a staged change hidden by restored working bytes, and moving HEAD/branch.
- **All 10 mutation controls passed and all 10 weakened implementations were
  detected.** Removing the integration dispatch guard changes the expected
  diagnostic while the independent audit validator still refuses the operation;
  removing the audit previous-state or terminal-row guard admits invalid state
  and is caught. The independent review states this distinction explicitly.

The [independent review](review/c2-independent-review.json) has no unresolved
findings and retains its probe and mutation logs. Source fingerprints stayed
unchanged across the recorded regression runs. Scratch repositories lived
under the worktree's parent on `/home`, outside the checkout.

No Lean input changes in this submission. These worker checks do not claim a
full project build, umbrella `make test`, full honesty scan, deployment or
public readback. Claude retains those integration gates. The two baseline
failures described by the user (`docs-gate-selftest` in a fresh worktree and
`header-stats-regression` C3) were not rerun or reclassified here.

## Integrator requests

The existing `make test` recipe already contains the two lines needed:

```make
	@python3 tests/test-coordination.py
	@python3 tests/test-coordination-dispositions.py
```

Retain both lines; no Makefile addition is necessary. The Makefile was neither
claimed nor edited. No canonical-store changes are included in C2. The
integrator seat and lifecycle responsibilities remain as approved in AGENTS.md
rule 3; no lifecycle or deployment command was run by this worker.

After combining C2 and the glossary submission, renew the glossary source
reviews that cite the changed coordination manual or script, and regenerate
their derived outputs. The ten affected IDs at the frozen glossary head are
`session`, `supersession`, `autonomy-levels`, `session-objective`,
`release-audit`, `parallel-session`, `worktree-isolation`,
`coordination-integrator`, `path-claim`, and `verified-handoff`. Their existing
source hashes will no longer match after C2. Review the definitions against the
actual integrated sources, preserve historical receipts, then run
`python3 scripts/check-glossary-coverage.py --gate --require-reviewed --corpus`.
This is an integration request because the glossary files are outside C2's
claims; neither frozen submission was modified to update another task's data.

The glossary coordinator and gate are independently confirmed submitted at
`54b8dfeb3c534c0ba684453047eadc0c9f038630`; all three exact batch heads are
ancestors and origin matches. See [the verification](glossary-submission-check.json).
Their own handoff contains their canonical-store requests. C6 hydrogen remains
submitted at `e34900049d0671b497814568557170b4d406bd93`; this worker made no
changes to that branch.

## Outcome and limits

The review findings were useful and are accepted. No new error in Claude's
landing was identified by this scoped C2 review. The registry is still a
cooperative protocol for processes running as one user, not an authentication
boundary against arbitrary filesystem writers. A committed evidence receipt
binds bytes to a commit; it does not certify the evidence's scientific content.
The work is ready for exact-SHA integration review, with publication left to
the named integrator.
