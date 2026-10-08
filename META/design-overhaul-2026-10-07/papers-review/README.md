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
