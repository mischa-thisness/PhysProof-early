# Closeout stays bound to its assigned session

Observed 2026-10-09 during session 929, by Codex.

The first closeout attempt was stopped by its missing-SVG gate. During that
run, another authorized chat added an auxiliary account for session 928.
Phase B selected the newest modified journal, so it checked
`session-928-physics-stats-audit.svg` rather than the existing, validated
`session-929.svg`. Phase D correctly refused publication of its selected
artifact set. The summary displayed `?` because Phase E never assigned SID;
`.session-number` remained 929. The failed run is retained here.

The repair uses the session ID captured at startup for the canonical journal,
SVG and recap. Closeout no longer infers another session or creates a future
stub from journal age. Startup retains allocation and draft creation; the
existing early continuity gate still requires authored current-session records.
No SVG or editorial bypass is enabled.

Validation: `bash -n scripts/end-session.sh`, four actual shell-block regression
cases and the existing 23 workflow tests pass. The new cases cover a newer
auxiliary journal, missing current artwork despite another account's artwork,
a newer future-session journal, and a mutation restoring the old mtime selector.
The old selector reproduces the wrong missing-artwork block. The new regression
is included in `make test`. These checks exercise selection and the existing
missing-file guard; they do not certify artwork rendering or deployment.

Normal closeout and publication are pending a retry at this checkpoint.

## Retry outcome — 2026-10-09

The normal retry succeeded: session 929 closed in 464 seconds, then the combined
code deployment passed with zero freshness failures. See `publication.json` and
`retry-publication.log.gz`. The loop subsequently reserved session 930. This
confirms the repaired selector passed the real publication path without a gate
bypass.
