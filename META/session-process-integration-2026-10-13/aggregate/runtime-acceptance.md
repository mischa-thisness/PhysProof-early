# Integrator runtime acceptance

Investigation: `session-process-integration-2026-10-13`. User authorized the
integration follow-up with “Do it to it.” The current designated integrator
accepted the queue after its experimental publication and reconciliation of
session 954. This worker has no assigned session and does not run canonical
startup, closeout, publication, or emissions.

## Landing prerequisites

Use the final exact submitted aggregate commit, preserving the existing audit
and upstream history. Review the source manifest and any later upstream overlap.
Preserve canonical dirty work, and regenerate pure reports from integrated
sources rather than importing worker-generated canonical stores. Do not infer
ownership from an observed loop or from a stale lease.

The candidate must have a successful full `make test`, focused lifecycle checks,
normal hooks/signature verification, a full build through
`bash scripts/lake-build.sh`, and strict local dashboard smoke. Record the exact
source commit and dependencies for every result. An earlier source-equivalent
result must identify the unchanged files and its limits. Close registry claims
only after the submitted source is verified in the landed main revision.

## One real session

After the preceding publication has finished and the integrator has reconciled
session 954, run one normal startup and closeout under the integrator's explicit
identity. Reserve the new session only through canonical startup. Keep complete
stdout/stderr logs and actual command exit codes; if using `tee`, capture the
command's `PIPESTATUS` immediately or use a wrapper that waits for it directly.

Record:

1. Canonical checkout/branch, entry SHA, assigned session ID, active owner,
   and before/after working-tree state. Attribute pre-existing dirty records.
2. `make session` exit code and complete log, generated briefing and sidecars,
   regime/governance producer statuses, and any degraded helpers. Verify that
   readiness is announced only after required startup work succeeds.
3. Reading verification from the actual calling transcript and selected topics.
   A missing transcript remains unverified; a self-authored checklist is not
   evidence that the documents were read.
4. Normal session work and authored continuity evidence, then the ordinary
   `make end` path. Record full closeout status, governance opening/closing
   logs, temporal provenance, and the dated current-session `session_end`
   archive. The closing temporal snapshot precedes that event, so it alone
   cannot establish that the current closeout event was archived.
5. Daemon PID receipts, exact command/checkout identity, and current heartbeat
   observations before startup and after closeout. Independently verify that
   the owned daemon processes exited. Preserve unresolved/replaced PID
   records; an error or a survivor must not be called successful cleanup.
6. Continuity validation, ending local commit, remote main readback, hosted
   checks, deployment receipt/nonce, and public full-tier freshness as distinct
   observations. A successful local command is not evidence of publication.

Unexpected failures should be recorded and repaired in the existing ownership
workflow. Do not bypass required checks, reserve a duplicate session, rewrite
historical records, or rerun publication while another owner is using it.

## Scope limits

This acceptance run checks normal lifecycle behavior in the real environment.
Isolated failure controls cover destructive or expensive negative paths without
deliberately breaking production. The location checks remain cooperative: this
work does not add a universal lifecycle lease or cross-machine fencing.
