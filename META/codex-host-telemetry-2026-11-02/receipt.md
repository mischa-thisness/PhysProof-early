# The machine behind the proof

Author: Codex host telemetry worker. Investigation: `codex-host-telemetry-2026-11-02`.
No coordinator session assigned; no session lifecycle or publication invoked.
Base: `2cb0de8a1f2fc27161648c3535d7a540ce60d19c` (fetched origin/main, supplied by parent).

The Live telemetry header now shows four compact instruments across its available
width: observed Lean compiler activity, CPU utilization, available RAM, and drive
read/write traffic. Each instrument carries a real observed history; the header
names the exact duration and number of available samples. The Details & history
dialog adds RAM, Lean RSS, drive capacity and throughput plots plus the observed
Lake/Lean target names, memory and elapsed time. Secondary readings stay there.

Timestamp normalization orders and deduplicates observations without mutating
input, uses collector time ahead of delivery time, and rejects invalid or
materially future timestamps. Stale data remains historical, and current job
progress requires a fresh build observation and consistent non-null counters.
Missing data never becomes zero; chart lines stop at missing values or gaps over
one minute. CPU mean is explicitly the sample mean, not a time-weighted estimate.

The collector adds optional disk capacity from the filesystem containing the
project; host-wide I/O is labelled separately. No daemon was started, stopped,
restarted or otherwise changed. Capacity will appear after the integrator's normal
collector reload; earlier samples explicitly say capacity was not reported.
The server's existing 60-observation ring is unchanged. This is recent recorded
history, not a new persistent or multiday archive.

## Owned files

- `dashboard/src/html/surface-refresh.js`
- `scripts/emit-sysmetrics.py`
- `tests/host-telemetry-history.mjs`
- This receipt directory.

Existing exported fragment names, `renderTelemetryHeader`, `refreshTelemetry`,
`telemetryChart`, the first Details button, modal IDs, units toggle focus,
`.host-status-row` flex display and `.host-metrics` grid remain compatible.
No Lean source, API schema requirement, proof count, registry or source data changes.

## Local verification

- Before edits: `node tests/dashboard-surfaces.mjs` passed.
- `node tests/host-telemetry-history.mjs` passed: timestamp order/deduplication,
  future and invalid clocks, null/zero trends, exact history duration, time-scaled
  gap paths, freshness/progress boundaries, HTML escaping, four instruments and
  historical modal content.
- `node tests/dashboard-surfaces.mjs` passed: legacy freshness/zero/null/gaps
  contract and the broader existing surface unit suite.
- `node scripts/validate-dashboard-js.js` passed source checks, V8 syntax of four
  SPA scripts and all 21 stylesheet/12 script exports. The first built-worker scan
  was explicitly inconclusive before the normal commit hook built `dashboard/dist`.
- `python3 -m py_compile scripts/emit-sysmetrics.py` passed.
- In-process read-only collector probe mocked `psutil.disk_usage` to a 3/7/10 GiB
  filesystem and checked all four fields, then raised `OSError` and checked nulls.
  No emission or daemon launch occurred.
- `git diff --check` passed.
- The normal signed commit hook built the dashboard successfully and passed its
  source/prose gates. After that build, the complete JS validator passed,
  including the built-worker bad-pattern scan. Hook-regenerated
  `dashboard/src/data/unified-validation.json` was left unstaged, outside this
  task's owned source changes; dependency links likewise remain untracked.

Combined dashboard build, smoke and responsive browser inspection belong to the
parent worker's integrated change. Canonical integration, collector adoption,
deployment and live readback remain separate required integrator actions.
