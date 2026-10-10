# Graph decoration removal — live verification

The lens icon beside the graph controls and animated sidebar cat are removed from the public dashboard. Codex refreshed the existing browser tab and checked that both DOM selectors have zero matches. The graph controls and node inspection panel remain present.

The four source files were changed in the main working tree. Dashboard build and syntax checks passed in an isolated checkout, as did 23 graph interaction checks. Because the main checkout contains another session's uncommitted work, this publication applied the same 19 uniquely matched UI edits to a copy of the deployed Worker. The changed graph renderer, controls renderer and filter function were compared against the edited source at runtime. The rest of the deployed Worker and its embedded data were preserved; existing Worker settings and bindings were compared after upload and retained. No KV data was published, no Lean sources changed, and this record makes no new header-freshness or Lean-build claim.

The exact candidate passed JavaScript parsing, the dashboard smoke test, and all 23 interaction checks before upload. After upload, the Worker bytes matched the candidate exactly, public HTML contained neither decoration nor its animation handlers, and the production smoke test passed all hard assertions with the existing D3 fallback warning. The browser tab was refreshed successfully.

Receipts: `verification.json`, `deploy-receipt.json`, `artifact-changes.json`, `interaction-check.json`, `local-smoke.log`, `live-smoke.log`, `source.patch`, and `live-dashboard.jpg`. The private rollback copy remains at `/tmp/physproof-graph-deploy/live-before.mjs`; credentials and Worker settings are not included in this directory.
