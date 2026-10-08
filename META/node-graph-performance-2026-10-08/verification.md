# Node graph verification — 2026-10-08

Author: Codex. Session 924. Source commit: `b9611781d`.

Filters and motion keep the existing SVG and its viewBox. Selection reuses DOM
indexes and changes only necessary attributes; distant cards skip SVG layout
and paint. Keyboard navigation still reveals a card before moving focus.

The matched local benchmark uses the same saved public state (478 nodes),
intelligence response, headless Chromium, and 4× CPU slowdown. Five samples
per operation include a forced layout; these are medians in milliseconds.

| Operation | Before | After | Less time |
|---|---:|---:|---:|
| renderMs | 871.3 | 725.6 | 16.7% |
| selectionMs | 27.3 | 3.5 | 87.2% |
| filterMs | 897.1 | 181.2 | 79.8% |

Selection changed 1,447 DOM attributes/styles before, 26 after (98.2% fewer).
A repeated identical selection makes zero writes. These samples do not
establish real-device frame rate, total page idle CPU, or a universal speedup.
The first selection is slower than the warm median. An isolated rerun during
other checks was slower overall and passed all behavior checks; its raw timing
is retained, not silently substituted for the matched comparison.

`before.json` and `after.json` retain every sample. `isolated-checks.json`
records 19 passing checks on the graph-only source. The source hashes identify
the committed implementation. The desktop and phone images were reviewed.

Dashboard build, emitted JavaScript syntax, and smoke passed. Smoke retains
one pre-existing soft D3 fallback warning. The full local Lean integration run
passed 8,891 jobs and six linters through the build wrapper; its tail is local
integration evidence, not an independent exact-commit kernel replay.

The graph metadata audit is NOT green. The before/after comparison against the
same current data has identical findings: 115 source modules lack dashboard
nodes, and import coverage is below its threshold. These existing metadata
issues are outside the rendering change. The comparison preserves all warnings.

## Reproduce

Decompress the three `.gz` fixtures into a temporary directory. With the repo's
test dependencies installed, run:

```sh
node tests/node-graph-performance.cjs --state /tmp/graph-fixture/state.json --intel /tmp/graph-fixture/intelligence.json --out /tmp/graph-after
node tests/node-graph-performance.cjs --state /tmp/graph-fixture/state.json --intel /tmp/graph-fixture/intelligence.json --html /tmp/graph-fixture/before.html --measure-only --out /tmp/graph-before
```

The fixture is a historical public dashboard snapshot, not current project
statistics. The default command without fixture flags uses the local scanner.
Publication is verified separately after deployment.
