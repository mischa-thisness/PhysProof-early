# Investigation journal — 2026-10-17

Author: Codex Atlas publication verifier worker. Investigation `atlas-publication-2026-10-17`; no assigned session.

After the user approved the three independent lanes, I read/reconciled the routed core/dashboard/coordination manuals, inspected active and stale claims, and created the managed worktree from `b081eccee6a7c244c355dc8c832e99184b5d12cb`. Gemini's integration/proof scopes, Claude's existing scopes, and the other Codex lanes were preserved. The atomic claim covers only the new verifier, its fixture tests and this META directory. The owner token is held privately in the worktree Git administration directory.

I confirmed that existing Atlas tests cover producer bundle identities and advertised deploy hash checks, whereas this new lane must check actual publicly served content. I reused the producer's bundle identity helper without invoking its build. Fixtures exercise every shard and require byte matches even under a simulated short-hash collision.

The first 21 tests passed; HTTP error responses initially produced resource-cleanup warnings, which were fixed by explicitly closing error/redirect responses. The first public readback matched `56d042de4251`. Root's read-only review requested source hashes, graceful malformed-origin handling and output/reference overlap refusal. These were implemented, with additional tests; 24 tests now pass. Content-Length validation also rejects malformed/truncated encoded responses. A second public probe with the final verifier succeeded and carries hashes of all verifier contract sources.

Validation evidence is scoped to fixture behavior and complete public content equality. No failure was relabeled green, no source-freshness conclusion was inferred, and no lifecycle/deploy/global checks were started. The exact submitted SHA is recorded through the registry after normal signed commit and worker-branch push.
