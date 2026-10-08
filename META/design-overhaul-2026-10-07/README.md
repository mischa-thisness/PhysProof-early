# Design overhaul verification — session 922

Author: Codex. Implementation commit: `8354e68ac`.

| Check | Outcome | Receipt |
|---|---|---|
| Built Worker, 49 routes | 214 theme/viewport cases pass; no horizontal overflow | `layout-report.json` |
| Published app, seven main routes | 28 theme/viewport cases pass; controls pass | `production-layout-report.json` |
| Live behavior | Filtering, history, reader focus, keyboard, scrolling and failure states pass | `live-continuity.txt` |
| Header metric semantics | Pass | `header-metrics.txt` |
| Progress / Roadmap rendering | Pass | `progress-rendering.txt`, `roadmap-rendering.txt` |
| Emitted client JavaScript | V8 syntax, escaping and build configuration pass | `javascript-validation.txt` |
| Dashboard smoke | All hard checks pass; pre-existing D3 fallback warning | `smoke.txt` |
| Progress browser, optional CDN resources blocked | Passed Progress assertions, then timed out at selected Atlas declaration | `progress-browser-limit.txt` |
| Same Atlas path in normal browser | Selected declaration, populated inspector and Back pass | `interactive-atlas.txt` |
| Heartbeat publication | Public entry 700 exactly matches authored entry | `heartbeat-publication.json` |

At 390px the header measures 196px, down from the 430px baseline. At 1440px
it measures 276px, down from 399px. The full desktop metric set and the phone
disclosure retain their original evidence semantics.

The layout suite checks self-hosted fonts, the shared type contract, horizontal
overflow, available content space, semantic text-token contrast, page errors,
palette keyboard operation, graph selection semantics, phone navigation and
reduced motion. Optional third-party CDNs are deliberately blocked in this suite.
The local preview proxies public API reads and supplies story Markdown from
local milestone documents. Public-page checks use the real deployed API.

These checks are not full accessibility, print-pagination, mathematical or
every-device certification. The normal-browser Atlas observation covers one
specific declaration-navigation path; it does not erase the earlier restricted
test's failure or certify every rendering mode.

## Publication followup — 2026-10-08 UTC

The Worker upload, production JavaScript validation, 16 production smoke checks,
11 API probes, and session-journal readback succeeded. The first complete deploy
returned exit 2 because source revisions and derived inputs changed during the
shared publication. A first data-only retry also observed different revision
stamps. Both failures are preserved in `deploy-first.txt`, `freshness-first.json`,
`data-retry-first.txt`, and `freshness-retry-first.json`.

After the source revision stabilized, the data-only retry passed. The independent
full freshness check then passed against revision `a39b57137`: **0 STALE,
0 FIDELITY, 0 REGRESSED, 0 INCONCLUSIVE, 0 instrument failures**. See
`data-sync-final.txt`, `fidelity-final.json`, `freshness-final.json`, and
`freshness-final.txt`. This later success does not change the earlier exit codes.
