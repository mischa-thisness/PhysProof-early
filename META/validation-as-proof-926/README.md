# Session 926 validation evidence

These records concern the Validation as Proof rewrite, implementation commit
`e0a7759e2`. They are not a fresh public-checkout verification receipt and do not
claim independent Lean kernel replay.

- `lean-build.log.gz`: full output of `bash scripts/lake-build.sh`.
- `lean-build-summary.txt`: scope and final success lines, 8,928 jobs.
- `dashboard-smoke.log`: local dashboard smoke; all hard assertions passed,
  one existing D3 fallback soft warning. API responses are mocked by this suite.
- `interaction-check.log`: paper script boundary/interaction checks and export
  synchronization.
- `javascript-check.log`: dashboard source and bundle syntax validation.
- `source-hashes.json`: hashes for the canonical page, derived text, and bundle.
- `page-publication.json`: exact public readback of the essay's main HTML, CSS,
  and interactive script, excluding the shared Worker chrome.
- `heartbeat-publication.json`: authored heartbeat 723 matched to the public API.

The live browser additionally verified the mutation result and the actual source
viewer at `PhysProof/Validation/MutationTest.lean:327`. Desktop light/dark and
390px/320px layouts were inspected locally through the Worker; 320px document
width equaled scroll width after the narrow-grid correction. Browser tools reported
no runtime errors on the public page. See the session journal for observations and
publication follow-ups. No claim of screenshot-based verification is inferred from
the unit checks.

Deployment completed with exit 0. `deployment.log` retains the full normal-pipeline
output; `header-freshness.json` records the final full comparison with no stale,
fidelity, regressed, inconclusive, or instrument-failure findings. The final
journal follow-up resolves the capsule's then-pending data-sync status.
