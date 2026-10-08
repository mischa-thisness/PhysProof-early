# Papers review followup

Five user browser annotations led to the Search button, outlined navigation,
four metric groups, title-height logo, and collection navigation with existing
proof stories and reading tools. `JOURNAL/session-922-design-review.md` records
the design decisions and limits.

- `build.txt`, `javascript.txt`: complete Worker build and emitted JavaScript.
- `header-regressions.txt`: unchanged header-data semantics.
- `smoke.txt`: all hard checks pass; existing optional D3 fallback warning.
- `layout.json`, `layout.txt`: 16 Papers/Live/Progress/Roadmap cases, both
  themes, phone and desktop; no failures.
- `interactions.json`, `interactions.txt`: eight additional viewport cases,
  320–1440px and short landscape; logo alignment, Search/focus, collection
  links/reload, overflow and metric disclosure.
- `heartbeat-publication.json`: heartbeat 704 matched the exact public entry.

The local preview served built Worker HTML with public API reads. The design
suite blocks optional renderer CDNs. This does not certify every rendering
mode, screen reader, print layout, or any mathematical claim. Screenshots are
point-in-time observations; live metrics can finish loading after first paint.
The first grouping draft crowded tablets; the final layout uses a bounded
disclosure below 1024px. Publication has a separate deploy receipt.

## Published interface

Code commit: `d90a9bac6`. Both Git remotes received it. The public Worker
passed HTML and JavaScript validation and 16 production smoke checks.
`published-layout.json` records four additional public Papers cases (both
themes, phone and desktop), with no failures. `published-interactions.json`
checks the annotated 1035px viewport and 390px phone, including Search focus,
collection deep links/reload and metric disclosure. All fourteen added story
and tool destinations returned their expected pages (`published-destinations.json`).
The `published-papers-*` images were captured after the full metric data loaded.

These are interface/publication receipts. The full deploy command additionally
refreshes and compares the moving research tree; its final outcome is recorded
separately rather than inferred from the UI checks.

## Full deployment outcome

`make deploy` published the Worker and data successfully, then exited 2 because
the final research-data freshness gate did not pass. The earlier fidelity
comparison passed with zero failures: live values matched the values shipped.
The full comparison reported 1 STALE (the published census was not current),
5 INCONCLUSIVE comparisons affected by concurrent tree changes, and 1
instrument failure because `heartbeats.json` changed during the check. The
interface build, JavaScript checks, public interactions, 16 production smoke
checks and 11 API-route checks passed. See `deploy.txt` for the exact output.

Other chats changed Lean files, committed new proof work and updated narrative
stores during publication. This receipt does not certify research-data
freshness, nor treat the final deployment gate as successful. Repeating a full
publication against that moving tree is outside this interface followup.
