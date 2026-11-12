# Verification Receipt — Dashboard Observatory, Epistemic Truthfulness & Interactive Labs (Waves 1–5)

- **Task ID**: `gemini-dashboard-observatory-and-labs-2026-11-11`
- **Branch**: `gemini/dashboard-observatory-and-labs-2026-11-11`
- **Base Commit SHA**: `768f3ac68f540e4a1e661089ef08c4b6b6687fe3`
- **Prior Branch Commits**:
  - `7d8d9fe91eb1122daab72c06be648f47c02bfd19` (Waves 1–2)
  - `5ff027049786833d50083869682e9a5f3c114111` (Wave 3)
  - `1dbccc1ba8124ba14f5e680efee29b86d8a4876c` (Wave 4 epistemic truthfulness & deploy-gate remediation)
- **Seat / Owner**: `Gemini 4 Carbon (Antigravity worker)`
- **Date**: `2026-11-11` (Waves 4–5 remediation & minor-finding polish: `2026-11-12`)

---

## 1. Wave 5 Minor-Finding Polish (`2026-11-12`, on top of `1dbccc1ba812`)

Closes all 7 remaining minor findings from `META/claude-integration-2026-11-12b/review-result.json` (`[2].review.findings[8..13]`, `overstatements[4..5]`, and `[5].review.findings[5]`) plus `renderLiveView` isolated-VM compatibility for `tests/session-vitals-ui.mjs`:

1. **Satellite `[data-lean-decl]` Pins Verified Against Disk (`dashboard/src/html/spectral-gap.html`, `dashboard/src/html/chsh.js`, `dashboard/src/html/darwinism.js`, `tests/test-dashboard-labs-and-fixes.mjs`)**:
   - Removed the three absent `BorelSpectralSupport.*` `data-lean-decl` attributes from unformalized proposed-idea elements in `dashboard/src/html/spectral-gap.html` and repointed `spectral-gap.html`'s proved foundation links, `Plot A`, and `.lean-pin-chips` exclusively to verified declarations on disk in `PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean` (`PhysProof.BorelPVM.proj_Ioo_eq_zero_of_off_spectrum`, `PhysProof.BorelPVM.local_proj_zero_of_resolvent`, `PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum`) and `PhysProof/Analysis/UnboundedOperator/DiagonalMassGap.lean` (`PhysProof.UnboundedOperator.diagPVM_hasMassGap`).
   - Also repointed module-stem `data-lean-decl` attributes in `dashboard/src/html/chsh.js` and `dashboard/src/html/darwinism.js` to verified theorem identifiers on disk (`storz_falsifies_lhv` in `PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean`, `qdPhotonicObjectivityTestA_consistent` in `PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean`, and `collectiveSparseCodeTest_consistent` in `PhysProof/Validation/CollectiveComputationTest.lean`).
   - Added a hard regression check in `tests/test-dashboard-labs-and-fixes.mjs` (Group 2) scanning every `data-lean-decl="..."` attribute across `spectral-gap.html`, `chsh.js`, and `darwinism.js` against the full `PhysProof/**/*.lean` declaration index.

2. **CORS Allowlist Cleanup (`dashboard/src/api/cors.js`)**:
   - Removed `"https://physproof.org"` from `ALLOWED_ORIGINS` (leaving `"https://physproof.thisness.us"`, `"http://localhost:8787"`, and `"http://127.0.0.1:8787"`, with `env.ALLOWED_ORIGIN` supporting custom runtime origins), and added an explicit rejection assertion for `Origin: https://physproof.org` in `tests/test-dashboard-labs-and-fixes.mjs` (Group 3).

3. **Pinned Puppeteer Resolution & Honest `SKIP [browser]` Reporting (`tests/test-dashboard-labs-and-fixes.mjs`)**:
   - Removed unpinned `~/.npm/_npx/*/node_modules/puppeteer` directory scanning; Puppeteer now resolves strictly from pinned project paths (`tests/node_modules/puppeteer`, `dashboard/node_modules/puppeteer`) or an explicit `process.env.PUPPETEER_MODULE_PATH` opt-in.
   - When Puppeteer/Chrome is unavailable, Groups 6 and 8 emit `SKIP [browser]` (never `PASS`) and the summary explicitly reports `6/8 executed; 2 browser group(s) SKIP [browser]`.

4. **Build-Time `SPA_JS_HASH` & `SPA_CSS_HASH` Injection (`dashboard/esbuild.config.mjs`, `dashboard/src/html/shell.js`, `dashboard/src/lib/http.js`)**:
   - Precomputes `BUILD_SPA_CSS_HASH` and `BUILD_SPA_JS_HASH` via `node:crypto` in `dashboard/esbuild.config.mjs` and injects them via `define: { __BUILD_SPA_CSS_HASH__, __BUILD_SPA_JS_HASH__ }`.
   - `dashboard/src/html/shell.js` falls back to `sha256Hex(...)` only when `typeof __BUILD_SPA_JS_HASH__ === 'undefined'` (raw unbundled Node unit tests), and `dashboard/src/lib/http.js` lazy-initializes `SHA256_K` inside `sha256Hex` so esbuild completely tree-shakes both `sha256Hex` and `SHA256_K` out of `dashboard/dist/index.js` — eliminating the cold-start pure-JS SHA-256 pass on Cloudflare Worker isolates.

5. **60-Second Max-Age Cap on `_routeEtagMemo` (`dashboard/src/api/routes.js`)**:
   - Added `ROUTE_ETAG_MEMO_MAX_AGE_MS = 60_000`, stamped `recordedAt: Date.now()` in `rememberRouteEtag`, and routed all 4 `_routeEtagMemo` lookup sites (`serveRevalidatedKvJson` and `/api/decl-index`) through `getFreshRouteEtagMemo(key, stamp)` (`Date.now() - memo.recordedAt < 60_000`) so KV eventual consistency between `last-sync` and a payload key can never pin a stale ETag beyond KV `cacheTtl`. Verified with deterministic clock-advancement unit tests in `tests/test-dashboard-labs-and-fixes.mjs` (Group 4).

6. **`responsive.js` `>= 11px` Typography Floor (`dashboard/src/styles/responsive.js`, `scripts/validate-dashboard-js.js`)**:
   - Raised `.nav-more-btn .ps-caret` at `dashboard/src/styles/responsive.js:274` from `font-size: 8px` to `font-size: 11px`, and added `dashboard/src/styles/responsive.js` to `checkTypographyFloor()` in `scripts/validate-dashboard-js.js` (`Typography floor: 4 core stylesheets >= 11px OK`) as well as Group 7 in `tests/test-dashboard-labs-and-fixes.mjs`.

7. **`GridIsoperimetry` Sharded Module Layout Note (`dashboard/src/html/research-explainers.js`)**:
   - Updated `PP_RESEARCH_EXPLAINERS[2].sources[0].label` to `'Complement-cut mutual information and geometry (GridIsoperimetry.lean; Core.lean when sharded, with sections 45–48 in PerturbationStability.lean and 49–52 in AbsorptionAndTests.lean)'` while keeping `path: 'PhysProof/Targets/GridIsoperimetry.lean'` valid on disk and preserving `tests/research-explainers.mjs` word-count, plain-language, and theorem-match invariants.

8. **Isolated-VM Guard in `renderLiveView` (`dashboard/src/html/client-app.js`)**:
   - Guarded `renderRecordedEventTimeline` and `ppRenderEventStream` inside `renderLiveView` so `tests/session-vitals-ui.mjs` (`15/15` isolated-VM checks) passes cleanly alongside all 19 core dashboard and Atlas suites.

---

## 2. Wave 4 Epistemic Truthfulness & Post-Deploy Gate Remediation (`1dbccc1ba812`)

1. **Finding 1 Fixed — `/labs` (`dashboard/src/labs/page.js`) + Removal of Unverified Pipeline Widgets (`dashboard/src/html/growth.js`, `dashboard/src/html/progress.js`)**:
   - Removed all unverified/non-existent Lean file and declaration citations and removed all vacuous `0 <= 0` claims across `dashboard/src/labs/page.js`, `dashboard/src/html/growth.js`, and `dashboard/src/html/progress.js`.
   - Rebuilt `GET /labs` around four interactive sandboxes anchored exclusively to verified, non-vacuous declarations in `PhysProof/**/*.lean`, with prominent `.labs-honesty-banner` and per-lab `.labs-sim-note` disclosures labeling all browser curves/grids as client-side JavaScript analytical/numerical illustrations (never Lean kernel execution):
     - **Lab 01 (`#wilson-plaquette`)**: Anchored to `PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean` (`PhysProof.WilsonGibbs.plaqAction_nonneg`, `PhysProof.WilsonGibbs.plaqAction_le_two`, `PhysProof.WilsonGibbs.exp_neg_wilsonGibbsAction_eq_prod`, `PhysProof.WilsonGibbs.plaqAction_activation_bounds`, `PhysProof.WilsonGibbs.su2_anchor_plaqAction_one`, `PhysProof.WilsonGibbs.su2_anchor_plaqAction_centerFlip`, `PhysProof.WilsonGibbs.su2_anchor_activation_extremes`) and `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean` (`PhysProof.Constructive.wilsonAction_gauge_invariant`, `PhysProof.Constructive.creutzRatio_areaLaw`), with explicit scope note that `PhysProof.yang_mills_existence_and_mass_gap_unconditional` in `PhysProof/Targets/YangMillsMassGap.lean` is axiom-discharged via `PhysProof.constructive_yang_mills_existence_axiom` (not proved in pure kernel).
     - **Lab 02 (`#pauli-jordan-lightcone`)**: Anchored to `PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean` (`PhysProof.PauliJordan.lorentzSquare_coordinates`, `PhysProof.PauliJordan.timeKernel_eq_zero_of_closedBall`, `PhysProof.PauliJordan.distribution_eq_zero_of_spacelike`, `PhysProof.PauliJordan.im_massShell_inner_eq_zero_of_spacelike`) and `PhysProof/Physics/QFT/FreeField/FreeScalarLocality.lean` (`PhysProof.freeScalarField_locality_constructed`, `PhysProof.freeScalarField_locality_compact_control`), with explicit scope note citing `PhysProof/Physics/QFT/FreeField/ScalarField.lean`.
     - **Lab 03 (`#quantum-darwinism`)**: Anchored to `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean` (`PhysProof.QuantumDarwinism.redundancy_le_of_capacity`, `PhysProof.QuantumDarwinism.objectivity_finite_in_bounded_region`, `PhysProof.QuantumDarwinism.broadcastQubit_plateau`, `PhysProof.QuantumDarwinism.broadcastQubit_full_env_ceiling`, `PhysProof.QuantumDarwinism.broadcastQubit_redundancy`), `PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean` (`PhysProof.QuantumDarwinism.redundancy_le_of_capacity_classical`, `PhysProof.QuantumDarwinism.bellPair_saturates_capacity`, `PhysProof.QuantumDarwinism.capacity_constant_lt_two_fails`), and `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean` (`PhysProof.QuantumDarwinism.SpectrumBroadcastStructure`, `PhysProof.QuantumDarwinism.quantumDiscord_nonneg`, `PhysProof.QuantumDarwinism.sbs_characterization`).
     - **Lab 04 (`#grid-isoperimetry`)**: Anchored to `PhysProof/Physics/Quantum/GridEntropy.lean` (`PhysProof.GridQuantumState.vonNeumannEntropy_le_volume`, `PhysProof.GridQuantumState.vonNeumannEntropy_le_compl_volume`), `PhysProof/Targets/GridIsoperimetry.lean` (`PhysProof.GridAreaLaw.two_mul_min_card_le_boundary_sq`, `PhysProof.GridAreaLaw.vonNeumannEntropy_le_half_log_boundary_sq`, `PhysProof.GridAreaLaw.eq_empty_or_eq_univ_of_boundary_eq_zero`, `PhysProof.GridAreaLaw.isoperimetry_equality_two_by_two`), and `PhysProof/Targets/GridAreaLaw.lean` (`PhysProof.GridAreaLaw.corner_boundary`, `PhysProof.GridAreaLaw.UniformAreaLaw`), explicitly and prominently disclosing that `PhysProof.GridAreaLaw.uniform_area_law_unconditional` remains **OPEN (`sorry`)**.
   - Added a hard regression gate in `tests/test-dashboard-labs-and-fixes.mjs` (Group 2) verifying all `12` `.lean` files and `38` declarations on disk and asserting zero vacuous headers.

2. **Finding 2 Fixed — Result Pages & `/live` Remove Fabricated `D_KL` Divergence & Tactic Cardiogram (`dashboard/src/results/page.js`, `runtime.js`, `style.js`, `dashboard/src/html/client-app.js`, `dashboard/src/styles/design-system.js`)**:
   - Removed `buildDklSparkStripHtml` and `buildCardiogramData` / `buildCardiogramHtml` (`#tactic-cardiogram`) from `/results/:slug`, rewriting `buildHonestyPrismHtml(result)` (`#honesty-prism`) around real `catalogue.json` fields (`Proof kind`, `Axioms`, `Status & review`, `Decls & refs`) with `'unrecorded'` fallbacks.
   - Replaced `/live`'s invented waveform polyline and forged turnstile with a 1D chronological `Recorded Event Timeline` (`#live-event-timeline`, `renderRecordedEventTimeline`, `scrubRecordedEventTimeline`).

3. **Finding 3 Fixed — Epistemic X-Ray Unrecorded Fallbacks & Removal of Hardcoded `"34 downstream"` (`dashboard/src/html/client-app.js`, `dashboard/src/atlas/ui/inspect.js`, `dashboard/src/atlas/main.js`)**:
   - Never defaults missing `axioms`, `proof_kind`, or review/trust metadata to `"Pure"`, `"Genuine"`, or `"Verified"`, rendering `"Axioms: unrecorded"`, `"Proof kind: unrecorded"`, `"Witness: unrecorded"`, and `"Review: unrecorded"` when absent. Removed the hardcoded `"34 downstream lattice/gauge theorems"` card from `/axiom-simulator`.

4. **Finding 4 Fixed — Residual Whisker Strict Finite Reference & Uncertainty Gate (`dashboard/src/html/client-app.js`)**:
   - Renders `<span class="emp-no-ref">No experimental reference</span>` (never `0` or `z=0.00`) whenever reference, uncertainty (`> 0`), or `predicted`/`theory_value` is absent or non-finite.

5. **Finding 5 Fixed — Snapshot-Stamped Module Counts & Historical `s879` Nerve Labeling (`dashboard/src/atlas/main.js`, `dashboard/src/atlas/shell.js`, `dashboard/src/html/client-app.js`)**:
   - Removed hardcoded `s879` counts (`387` modules, `3,018` hollow triangles) and `"Untwist Globally"` from `/atlas`; computed module/edge counts from `atlas.M` and `S.MEOF` with snapshot stamps and labeled `PhysProof/Foundations/Metatheory/LiveImportHollow.lean` seed chips and `open-road` explicitly as `"Historical s879 ..."`.

6. **Finding 6 Fixed — Post-Deploy Layer 2 Inline `<script>` Gate (`dashboard/src/index.js`, `scripts/validate-dashboard-js.js`)**:
   - Restored inline `<script>\n${SPA_JS}\n</script>` on `GET /` (`2,038,481` chars) while preserving `/assets/app.<hash>.js` and `/assets/app.<hash>.css`, and enforced `mainScript.length >= 50000` + `node --check` validation.

---

## 3. Quantitative Bundle & Verification Measurements (Final Wave 5 Build)

| Metric | Value | Notes |
| :--- | ---: | :--- |
| **Worker bundle (`dashboard/dist/index.js`)** | **`18,530,445` bytes (`18.53 MB`)** | `-288,820` bytes vs `768f3ac68f54` (`18,819,265` bytes); `sha256Hex` + `SHA256_K` tree-shaken out |
| **`GET /` Layer 2 main inline `<script>`** | **`2,038,481` chars** | Validated by `vm.Script` and `node --check` (`> 50,000` char gate; `4` scripts totaling `2,066,480` chars) |
| **2D Atlas client (`dashboard/dist/atlas/atlas.js`)** | **`262,299` bytes (`dc70eef2d76e`)** | Epistemic X-Ray HUD (`Axioms: unrecorded` bucket) + snapshot-stamped Light-Cone |
| **3D Argon client (`dashboard/dist/argon/argon.js`)** | **`601,312` bytes (`59f7c7e47e42`)** | `instancesDirty`, 2-pass `uAlphaPass`, `preserveDrawingBuffer: false`, accessible fallback |
| **Immutable SPA JS (`/assets/app.824de305ad3d9d7a.js`)** | **`2,044,365` bytes** | Build-time `node:crypto` hashed; `200 OK`, `max-age=31536000, immutable`, `nosniff` |
| **Immutable SPA CSS (`/assets/app.d6beba5f69d890fb.css`)** | **`239,397` bytes** | Build-time `node:crypto` hashed; `200 OK`, `max-age=31536000, immutable`, `nosniff` |
| **`GET /labs` HTML (`12` `.lean` files, `38` decls)** | **`107,078` bytes** | 100% of cited `.lean` files and Lean declarations verified on disk |

---

## 4. Owned Paths Changed / Created vs `768f3ac68f54` (`38` Files)

### Modified (`32` files)
- `dashboard/esbuild.config.mjs`
- `dashboard/package.json`
- `dashboard/src/api/cors.js`
- `dashboard/src/api/routes.js`
- `dashboard/src/argon/app.js`
- `dashboard/src/argon/gl3d.js`
- `dashboard/src/argon/shell.js`
- `dashboard/src/atlas/interact.js`
- `dashboard/src/atlas/main.js`
- `dashboard/src/atlas/shell.js`
- `dashboard/src/atlas/ui/inspect.js`
- `dashboard/src/html/chsh.js`
- `dashboard/src/html/client-app.js`
- `dashboard/src/html/darwinism.js`
- `dashboard/src/html/growth.js`
- `dashboard/src/html/papers.js`
- `dashboard/src/html/progress.js`
- `dashboard/src/html/research-explainers.js`
- `dashboard/src/html/shell.js`
- `dashboard/src/html/spectral-gap.html`
- `dashboard/src/index.js`
- `dashboard/src/lib/bundled-data.js`
- `dashboard/src/lib/http.js`
- `dashboard/src/lib/satellite-chrome.js`
- `dashboard/src/lib/site-registry.js`
- `dashboard/src/results/page.js`
- `dashboard/src/results/runtime.js`
- `dashboard/src/results/style.js`
- `dashboard/src/styles/base.js`
- `dashboard/src/styles/design-system.js`
- `dashboard/src/styles/responsive.js`
- `scripts/validate-dashboard-js.js`

### Created (`6` files)
- `META/gemini-dashboard-observatory-and-labs-2026-11-11/report.md`
- `dashboard/src/argon/fallback.js`
- `dashboard/src/labs/page.js`
- `dashboard/src/lib/glossary-palette.js`
- `dashboard/src/results/glyphs.js`
- `tests/test-dashboard-labs-and-fixes.mjs`

### Integrator Notes
1. **`tests/dashboard-worker-memos.mjs` (outside our claimed scope)**: Expects the pre-audit OpenGraph string `'650 proofs done, 8 open — Formalizing Yang-Mills from first principles.'` where `origin/main` (`4789393b8`) and this branch emit `'650 tracked closures, ...'`.
2. **Canonical prebuild artifacts**: `dashboard/src/data/unified-validation.json`, `dashboard/src/html/glossary.js`, and `docs/generated/dashboard-glossary.md` were left untouched on this worker branch; regenerate canonical reports at integration as normal.

---

## 5. Validation Commands & Recorded Outputs

### Build & Pre-Deploy Validator (Including Layer 2 `>= 50,000` Char Inline Script Gate & 4-Stylesheet Typography Floor)
```sh
(cd dashboard && npm run build)
git checkout -- dashboard/src/data/unified-validation.json dashboard/src/html/glossary.js docs/generated/dashboard-glossary.md
(cd dashboard && SKIP_PREBUILD=1 node esbuild.config.mjs)
node scripts/validate-dashboard-js.js
```
Output:
```text
atlas client: dist/atlas/atlas.js (262299 chars, hash dc70eef2d76e)
argon client: dist/argon/argon.js (601312 chars, hash 59f7c7e47e42)
  Source checks (shell.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (client-app.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (glossary.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (chsh.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (darwinism.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (satellite-chrome.js (CHROME_SCRIPT)): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (satellite-chrome.js (PAPER_TOC_SCRIPT)): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (growth.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (manifests.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  Source checks (labs/page.js): comment patterns OK, escaping OK, braces balanced, brackets balanced
  esbuild config: minify is true
  SPA inline scripts: V8 syntax OK (4 scripts, 2,066,480 chars; Layer 2 main inline script 2,038,481 chars)
  Template exports: 23 stylesheets, 15 script fragments, and 5 HTML templates OK across 31 modules
  Typography floor: 4 core stylesheets >= 11px OK
  Build output: no known bad patterns
  ✅ All pre-deploy validation checks passed
```

### Pinned Offline Run (`SKIP [browser]` Without Unpinned Cache Scanning) & Opt-In Headless Chrome E2E (`8/8 PASS`)
```sh
node tests/test-dashboard-labs-and-fixes.mjs
PUPPETEER_MODULE_PATH=/path/to/puppeteer node tests/test-dashboard-labs-and-fixes.mjs
```
Output (offline pinned default):
```text
PASS [1/8] Post-deploy Layer 2 inline script gate: GET / main <script> is 2,038,481 chars (node --check OK); /assets/app.824de305ad3d9d7a.js & /assets/app.d6beba5f69d890fb.css 200 immutable (build-time hashed).
PASS [2/8] GET /labs verified: 4 sandboxes, 12 .lean files & 38 declarations verified verbatim on disk, zero vacuous claims.
PASS [3/8] IP-keyed rate limiter isolation, universe-metrics guard, CORS DELETE + multi-origin, font nosniff.
PASS [4/8] ETag isolate/KV-metadata 304 fast-path, ?lite=1 zero-sessions-parse, and search _lc* precomputation.
PASS [5/8] Argon 3D WebGL2 fixes: instancesDirty, 2-pass uAlphaPass depthMask, preserveDrawingBuffer:false, fallback & single poll.
SKIP [browser] [6/8] Headless Chrome E2E skipped (pinned Puppeteer/Chrome unavailable in tests/node_modules or dashboard/node_modules; offline SPA invariants verified).
PASS [7/8] Epistemic truthfulness offline unit contracts: Honesty Prism, unrecorded X-Ray, Residual Whisker, s879 nerve labels & >=11px floor.
SKIP [browser] [8/8] Multi-surface Headless Chrome E2E skipped (pinned Puppeteer/Chrome unavailable in tests/node_modules or dashboard/node_modules).

DASHBOARD TRUTHFULNESS & LABS OFFLINE GROUPS PASSED (6/8 executed; 2 browser group(s) SKIP [browser]).
```
Output (with `PUPPETEER_MODULE_PATH`):
```text
PASS [6/8] Headless Chrome E2E: /labs 4 verified sandboxes, 3-tier ARIA Node Inspector, lazy tabs, whisker contract, ? HUD & .sc-live.
PASS [8/8] Multi-surface Headless Chrome E2E: /, /live, /progress, /growth, /axiom-simulator, /papers, /results/:slug, /chsh, /darwinism, /explain/spectral-gap & /atlas (0 console/page errors).

ALL 8 DASHBOARD TRUTHFULNESS & LABS TEST GROUPS PASSED.
```

### Existing Dashboard & Atlas Regression Suites Verified Passing (`20 / 20` Suites + `research-explainers` Offline Checks)
- `tests/result-pages.mjs` (9 groups, 10 results, 512 regions)
- `tests/live-graph-truthfulness.mjs` (19 regressions)
- `tests/papers-reading-contract.mjs` (29 research routes, 145 emitted scripts)
- `tests/spa-client-regressions.mjs` (5 groups)
- `tests/session-vitals-ui.mjs` (15 checks)
- `tests/dashboard-surfaces.mjs`
- `tests/dashboard-etag-revalidation.mjs` (10 cases)
- `tests/dashboard-api-headers.mjs`
- `tests/dashboard-write-guards.mjs`
- `tests/dashboard-route-snapshot.mjs`
- `tests/atlas-api-compat.mjs`, `tests/atlas-budget-agreement.mjs`, `tests/atlas-camera.mjs`, `tests/atlas-format-roundtrip.mjs`, `tests/atlas-frontier.mjs`, `tests/atlas-gloss-terms.mjs`, `tests/atlas-navigation.mjs`, `tests/atlas-spatial.mjs`, `tests/atlas-state.mjs`, `tests/atlas-verdict.mjs`
