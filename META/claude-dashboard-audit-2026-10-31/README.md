# Dashboard audit evidence, 2026-10-31

The report is `META/claude-project/dashboard-audit-2026-10-31.md`. This folder
holds the records behind it. Branch `claude/friendly-robinson-2ad4d3`, base
`52e2b9550`; the work is `629e28b2e`, `9de17582e`, `c2f55fa02`, `3c47ce9a5`,
`d8b8d56ca`, `0dc37182f`.

| File | What it shows |
|---|---|
| `findings-ledger.json` | All 141 audit findings: severity, verdict and vote count from adversarial verification, files, and the disposition (fixed in which commit, partly, open in reserved files, open, kept, or rejected). |
| `routes-baseline-52e2b9550.json`, `routes-round1-629e28b2e.json`, `routes-final-0dc37182f.json` | `tests/dashboard-route-snapshot.mjs` over 189 routes against an empty KV: status, content type, cache-control, length and sha256 for each. |
| `route-compare.txt` | `--compare` output. From baseline to round 1, only the SPA HTML changed; it is served at 7 paths (`/`, `/index.html`, `/live`, `/papers`, `/progress`, `/roadmap`, `/sorrys`). From round 1 to final, 84 pages shrink (stylesheet cleanup) and `/glossary-tooltips.js` grows (scope logic). Status, type and cache are unchanged on every route. The four feeds stamp the request time and are excluded. |
| `bundle-sizes.txt` | Worker bundle size, raw and gzip-9, at the baseline, after round 1 and at the final commit. |
| `smoke-final.log` | `node tests/dashboard-smoke.js` on the final build: all assertions pass, PAGE-ERR hard. |
| `test-dashboard-final.log`, `validator-final.log` | `make test-dashboard` and `node scripts/validate-dashboard-js.js` at the final commit. |
| `glossary-tooltips-pages-r2.log` | The glossary integration suite against a fresh build, with the Atlas served a v2 fixture. |
| `preexisting-unified-validation-render.txt` | `tests/unified-validation-render.mjs` fails on the same assertion against the baseline build, so the failure predates this branch. |

Reproduce a comparison:

```bash
cd dashboard && npm run build && cd ..
node tests/dashboard-route-snapshot.mjs > /tmp/routes.json
node tests/dashboard-route-snapshot.mjs --compare META/claude-dashboard-audit-2026-10-31/routes-final-0dc37182f.json /tmp/routes.json
```

The build regenerates `dashboard/src/html/glossary.js` and
`docs/generated/dashboard-glossary.md`. That regeneration is the same at the
baseline and here, so revert it with `git checkout --` after building.
