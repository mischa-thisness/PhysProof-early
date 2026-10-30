# Single-file reservation handoff companion

This worker supplies an owner-authorized, atomic split of one exact file from
an active coordination task. It supports the user-approved transfer of
`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean` to the RC2
preparation checkout while preserving Claude's other 26 reservations and dirty
docstrings. The tool itself has not been run against the live registry.

The source dependency is fetched `origin/main` at
`52e2b95502ea4ed8d87783169da5fb2cf707469a`. The worker branch is
`codex/coordination-single-file-handoff-2026-10-29`, in
`/home/mischa/projects/PhysProof-worktrees/codex-coordination-single-file-handoff-2026-10-29`.
Its claim is `lean436-neural-handoff-tool-2026-10-29`, covering only this directory,
`scripts/coordination-split.py`, and `tests/test-coordination-split.py`.

## Behavior and authority

The companion imports its sibling `scripts/coordination.py`. It reuses that
module's registry transaction, exclusive lock, current-token and owner-location
checks, literal file/Git-object validation, schema validation, and atomic save.
It does not alter the canonical coordinator, its tests, or the coordination
manual, whose paths belong to another worker.

The current owner runs the command from its recorded worktree and named branch,
with its current token, explicit `PHYSPROOF_AGENT`, and an acknowledgment that the
exact source file is frozen. Lost tokens are recovered only through the existing
`coordination.py reissue` operation. Expired active tasks may split, as with the
existing owner handoff; the source expiry is not renewed. Submitted and released
tasks cannot split.

The file must be an exact scope in the original task, with at least one other
scope remaining and no remaining directory scope covering it. Integrator paths,
overlaps, existing destination task IDs, aliases, symlinks and non-files are
rejected. The source's current SHA-256 must match a regular-file Git blob at an
explicit preserved commit, retained by an explicitly named branch or tag.

The recipient must be another worktree of the same Git repository, on the exact
named branch and HEAD supplied by the caller. Only its target file must be clean
and committed. Other source and destination files may be dirty. The recipient's
file can have a different baseline: this operation transfers the reservation
without copying, merging, validating, committing or otherwise modifying source.

Within one locked save, the original task loses only that exact scope and gains
one history event. Its ID, owner, worktree, branch, base, token, expiry,
dependencies, evidence and prior history are retained. A new active task gets
one exact-file scope and a new token. Both history entries use the existing
`action: handoff` with `transfer: single_file_split`; no new `operation` value or
schema version is introduced. The output omits the original token and includes
the new destination token, so it must be captured privately.

## Proposed owner execution after review

These are the agreed identities, not an execution receipt:

| Item | Value |
| --- | --- |
| Source task | `claude-honesty-docstrings-2026-10-26` |
| Source worktree | `/home/mischa/projects/PhysProof-worktrees/claude-honesty-loose-ends-2026-10-26` |
| Source branch | `claude/honesty-loose-ends-2026-10-26` |
| Source file SHA-256 | `7cf56bcbdbcbd8a8aa993fbd3f2a5e6cfb6c6661ce47367880a9d0f6e72ead8f` |
| Preserved commit | `2a4cce5461d9a93702ea9a1c27582669bde58b48` |
| Preserved ref | `refs/heads/claude/handoff/neural-approximation-docstrings-2026-10-29` |
| Preserved blob | `1d7ef912f7e331c8b635e92437a41dfc29aca5df` |
| Destination task | `lean436-rc2-neural-2026-10-29` |
| Destination owner | `Codex RC2 preparation coordinator` |
| Destination worktree | `/home/mischa/.codex/worktrees/lean436-wilson-two-copy/PhysProof` |
| Destination branch | `codex/lean436-rc2-prep-2026-10-29` |
| Destination base | `df154638e1d3e03aae81fe3c9601f491a29500ae` |

The acknowledged owner first uses normal token reissue if needed. It can then
run the companion with these values, `--file` equal to the exact path above,
`--token` supplied from its private current-token receipt, and an explicit
`--acknowledgment` describing the already-approved freeze and single-file
transfer. Run `python3 scripts/coordination-split.py --help` in the tooling
checkout for the complete CLI. Execute the actual split from the source owner's
checkout, pointing to the reviewed companion's absolute path; `--root` cannot
substitute for the caller's owner location. Use `umask 077` and redirect the
result to a private receipt outside Git. Do not put either token in this record.

After success, the original token remains valid for the other 26 scopes and the
new token belongs to the destination task. The RC2 coordinator separately applies
the preserved docstring commit and its port changes, then validates those exact
source bytes. This tool does not establish that those changes compile or that
any Lean/kernel verification passed.

## Validation and limits

`validation.json` records the tested hashes and commands. The companion tests use
disposable repositories/worktrees and isolated registries, including 26 dirty
unrelated source files. They test exact-scope/token/evidence preservation, one
atomic save, schema-1 compatibility, held-lock timeout, rollback on failed final
validation and save, submitted-source rejection, source/ref/hash mismatch,
source changes during final checks, invalid destinations, unrelated destination
dirty-file preservation, and CLI token redaction. Existing coordination,
disposition and cleanup suites also pass. No live split or Lean build is part of
this tooling validation.

The registry coordinates cooperative same-host writers. Its lock cannot prevent
an unrelated process from editing a file or moving a Git ref after the final
checks. The owner acknowledgment supplies that freeze boundary. Tokens and actor
labels are the existing ownership mechanism, not cryptographic identity. The
tool checks preserved Git objects and hashes but does not verify commit
signatures or make a remote backup. The source preservation signature and
owner acknowledgment are separately reviewed by the coordinator. Old readers
accept the existing history action and descriptive fields, but do not enforce
special semantics for the added transfer metadata.
