# Remove redundant header Progress button — handoff

User requested removal of the top-header Progress button because Live already links to Progress. On 2026-10-13, the user approved coordination with the integrator chat **Choose a work topic**, then requested a usage-conscious wrap-up with notes, commit, push and deployment when reasonable.

Prepared patch: `proposed-header.patch` in this directory. It removes one header navigation entry, changes the existing browser assertion to expect absence, and corrects three guide descriptions. It preserves the Live summary link, Explore/phone More, command palette and `/progress` route. No product source has been edited yet.

- Author: Codex navigation worker.
- Task: `remove-header-progress-2026-10-13`.
- Branch: `codex/remove-header-progress`.
- Worktree: `/home/mischa/.codex/worktrees/remove-header-progress/PhysProof`.
- Exact preparation base: `6e6a59ec36c05874dc43829382b87d164657e56e` (fetched origin/main).
- Owned scope: `META/remove-header-progress-2026-10-13` only.
- Current source reservation: `session-vitals-ui-2026-10-13`, submitted SHA `9904519da1bea92c49aeac92cf7ea500ed6681a1`.
- Current guide reservation: `session-process-guide-2026-10-13`.
- Integrator chat: `01a135a3-3ee5-72c3-8288-2f558995790d` (**Choose a work topic**).

## Evidence and limits

`npm --prefix dashboard run build`, `node scripts/validate-dashboard-js.js`, and `node tests/dashboard-smoke.js` passed on the unmodified preparation base. Smoke reported one optional D3 fallback warning; all hard assertions passed. Logs are retained beside this note. These are baseline results, not validation of the proposed patch. `git apply --check` verifies the patch against the preparation checkout without changing source. No Lean source, statements, counts or shared schemas change.

Read-only review confirmed the existing Live link at `client-app.js:15851`, its anchor at `progress.js:297`, and overflow access at `client-app.js:5736` on this base. Existing `tests/session-continuity-browser.js:108` covers the Live summary link. `tests/progress-browser.js` has a separate pre-existing expectation for an Explainer link in More that may disagree with newer navigation; do not attribute that unrelated failure to this patch or silently remove unrelated checks.

## Continue

1. The named integrator finishes the current release, lands/releases the source and guide claims, then fetches and identifies the exact new origin/main. Its acknowledged intermediate candidate was `84deebea2c721d8cfbdeea5077fff3eb4cade193`; this is not a final release receipt.
2. Use an owned worktree based on that final revision. Claim `dashboard/src/html/client-app.js`, `tests/progress-browser.js`, and `docs/DASHBOARD-GUIDE.md` before applying. Preserve any current guide edits; the three navigation corrections are narrow.
3. Run `git apply --check` then apply `META/remove-header-progress-2026-10-13/proposed-header.patch` from this handoff revision (or apply its exact small hunks after review if context moved).
4. Build the dashboard; run its JavaScript validator and required smoke check. Verify in an actual browser at 1032×1365 and phone width that Graph has no header Progress button, Live has a visible Progress summary, clicking that link opens `/progress`, and overflow access remains available. Existing progress/continuity suites can provide broader coverage, subject to their baseline dependencies.
5. Commit with normal hooks/signing, push the worker branch, and submit the exact SHA and candidate validation. The named integrator performs the required combined build/smoke gates, integrates, deploys landed origin/main, and reads the public page back. Only then report the button removed from the live site.

The user asked to stop at this handoff to conserve usage. Publication remains pending with the named integrator; no deployment was attempted from this worker.
