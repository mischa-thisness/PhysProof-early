# Session-vitals research fixture repair

The isolated session-vitals VM omitted four research-panel bindings now called by the real Live renderer. The unchanged baseline fails with `ReferenceError: scResearchContext is not defined` before completing its first check. Production already defines these helpers through the session-continuity module; this is a fixture mismatch, not a production missing-symbol defect.

Only `tests/session-vitals-ui.mjs` changes. Two context lines provide empty `scResearchContext` and `scResearchReflectionStatus` renderers, an empty `scFilterHeartbeats` result, and `heartbeatsData: null`. The latter is needed because the function argument is evaluated before the stub is called. This follows the existing isolated `renderLiveStatus` fixture pattern in `scripts/dashboard-freshness/render_header.mjs`. No production source changes.

Removing those two exact inserted lines restores the entire baseline file. The real Live/vitals/ticker functions, complete production JavaScript syntax compilation, and all 15 existing checks and assertions remain byte-identical. The task is rooted at fresh fetched origin commit `5e0ee4a493d0442c54e725e0ce25963dbad2839f`; it has no dependency on the separate Atlas repair branch.

Validation in this private worktree:

- Baseline `node tests/session-vitals-ui.mjs`: exit 1, expected missing-helper failure; exact source/log/exit retained.
- Final `node tests/session-vitals-ui.mjs`: exit 0, all 15 checks pass. Node's existing `MODULE_TYPELESS_PACKAGE_JSON` warning for the unchanged dashboard JavaScript import is retained, not suppressed.
- `node --check tests/session-vitals-ui.mjs`: exit 0.
- Existing isolated `node tests/session-continuity-rendering.js`: exit 0, continuity-rendering smoke passes.

`make test-session` was intentionally not rerun at this base: its unchanged Atlas fixture fails earlier, and that repair is a separate submitted task. The combined integrated aggregate remains unverified. No Lean build, canonical edit, deployment, publication, or lifecycle action was performed. Parent owns registry submission and integration.

The task retains the exact baseline and final snapshots, command/UTC/source/log receipts, exit sidecars, production/manual pins, and independent source/log reviews. Source review plus observed local tests is distinct from independently rerunning the tests. The artifact manifest covers every owned file except the manifest itself.
