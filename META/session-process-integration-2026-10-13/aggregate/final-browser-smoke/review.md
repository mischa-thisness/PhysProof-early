# Final candidate dashboard smoke

Exact source: `b867fe83fbd8249263396a6f6ce792853e582e85`; Git tree: `a10b6b6f8a091027484caaf04397af6a166fccce`.

Dashboard compilation (`node esbuild.config.mjs`), `node scripts/validate-dashboard-js.js`, smoke-runner syntax, and `node tests/dashboard-smoke.js --skip-server --url http://127.0.0.1:42871` all exited 0. No `--soft` was used. Strict smoke has 16 PASS lines, zero hard failures and one built-in soft warning: VIZ-D3-02 fallback content under deliberately blocked D3. API calls are mocked by the suite; these results do not establish production KV behavior or hosted deployment.

Reused dependencies match exact candidate lockfiles and installed versions: Wrangler 4.94.0, esbuild 0.25.12, Puppeteer 23.11.1. Both candidate lockfiles are byte-identical to the prior pinned run. `dependency-reuse.json` records hashes and dependency sources. Node is v26.11.1. This is local dependency reuse rather than a fresh bootstrap.

A fresh disposable shared-object clone, isolated HOME and allowlisted environment were used. No credentials were copied. Local Wrangler used only private port 42871 and inspector port 54769. Its owned process group was stopped; the port is closed and no processes remain in that group. No canonical, authored glossary, Papers, or other source edits, no heavy Lean build, and no deployment were performed.

Normal build generation changed only `dashboard/src/html/glossary.js` and `docs/generated/dashboard-glossary.md`, updating 9 review-status labels for changed underlying sources. `generated-output.diff` and `generated-review-label-changes.json` preserve these changes for the integrator. The earlier temporal wording correction and ownership handoff remain separate from smoke.

Built Worker SHA-256: `6960f630fb83cf415454e53f5ac772f3411a3f63a4000677b516abc8ae906684`.

All prior smoke evidence remains untouched. This folder includes the full structured receipt, dependency checks, logs, copied screenshots, generated-output diff and SHA-256 manifest.
