# Wave 6C Receipt: `gemini-dashboard-observatory-and-labs-v2-2026-11-13`

- **Task ID**: `gemini-dashboard-observatory-and-labs-v2-2026-11-13`
- **Branch**: `gemini/dashboard-observatory-and-labs-v2-2026-11-13`
- **Owner / Agent**: `Gemini 4 Carbon (Antigravity worker)`
- **Base Commit (`origin/main`)**: `957c125a8b5dca21f8b65f6cd0c6b6b5ffd50eb5`
- **Ported Predecessor Reference (read-only)**: `7b7790328b5ad2c4c19306b9ef41b69c513d5f21` (`gemini-dashboard-observatory-and-labs-2026-11-11`, branched from `768f3ac68f`)

## Summary & Scope Preservation

Ported the dashboard observatory, `/labs` interactive physics sandboxes, external hashed SPA subroute asset caching, Worker ETag/rate-limit hardening, Argon 3D WebGL2 transparency/dirty-flag fixes, and 3-tier ARIA Node Inspector onto `origin/main` (`957c125a8b5dca21f8b65f6cd0c6b6b5ffd50eb5`), preserving 100% of `main`'s commits between `768f3ac68f..957c125a8b` across `dashboard/` and `scripts/validate-dashboard-js.js`, and closed all **14 reviewer findings** (6 Blocking/Major + 8 Minor) recorded in `META/claude-integration-2026-11-13/README.md` and `META/claude-integration-2026-11-13/review-result.json`.

Per Wave 6 ownership boundaries, `Makefile` was not claimed or modified:
- Deterministic non-browser truthfulness, Lean declaration/purity, interval-strip, and bundled-worker Layer 2 checks are wired directly into `scripts/validate-dashboard-js.js` (which `Makefile` already runs in `validate-js` and deploy).
- Full browser + offline verification is wired as `npm --prefix dashboard run test:labs` in `dashboard/package.json` (`node ../tests/test-dashboard-labs-and-fixes.mjs`).

## Closure of All 14 Reviewer Findings

### Blocking & Major Findings (1–6)

1. **Blocking #1 (`/labs` Lab 01 Quantum Darwinism vacuous theorem & field accessor)**:
   - Removed `quantumDiscord_nonneg` (flagged in `.vacuous-truth-report.json` for proving `0 <= 0`) and removed structure field projection `QuantumSBSWitness.mutual_info_zero` from `"Proved"` pills in `dashboard/src/labs/page.js`.
   - Replaced with verified, non-vacuous, pure-kernel `theorem` declarations in `PhysProof/Foundations/QuantumDarwinism/`: `SpectrumBroadcastQuantumCriterion.quantum_sbs_iff_perfect_readout`, `SpectrumBroadcastQuantumCriterion.mutualInfo_zero_iff_product`, `SpectrumBroadcastUniqueness.classicalInfo_eq_entropy_iff_perfect_readout`, `PureEnvironmentHolevo.holevoBound_le_vonNeumannEntropy`, and `DiscordZeroStructure.mutualInfo_eq_classicalInfo_of_blockDiagonal`.
2. **Major #2 (`/labs` Lab 03 general-`N` GHZ overclaim)**:
   - Removed every claim that a general-`N` GHZ theorem is proved in Lean. Scoped Lab 03's title, subtitle, pill badges, prose, and interactive controls strictly to what is proved in `PhysProof/Physics/Quantum/BellTheorem.lean` (CHSH `chsh_quantum_witness`, `tsirelson_bound`, `chsh_classical_bound`) and `PhysProof/Foundations/Quantum/GHZLinearProgram.lean` (fixed two-party `N = 2, δ = 1/2` instances `two_party_max_violation_is_three_halves`, `noisy_violation_threshold_half`, `ghz_local_impossible_via_farkas`).
3. **Major #3 (`/labs` Lab 03 Bell-witness curve & numeric readouts)**:
   - Computed every SVG curve sample and live numeric readout directly from the exact CHSH correlator `S(θ) = 3 cos θ - cos(3θ)` (`S(π/4) = 2√2 ≈ 2.828 > 2`) and the exact fixed two-party LP threshold `p · (3/2) > 1 ⇔ p > 2/3` (`δ = 1/2`).
4. **Major #4 (4 sharded `GridIsoperimetry` declarations moved to `Core.lean`)**:
   - Updated all 4 moved declaration file paths from `PhysProof/Targets/GridIsoperimetry.lean` to `PhysProof/Targets/GridIsoperimetry/Core.lean` in `dashboard/src/labs/page.js`, `dashboard/src/html/research-explainers.js`, and `tests/test-dashboard-labs-and-fixes.mjs`. Verified all 15 `.lean` files and 43 declarations cited on `/labs` exist on disk at `957c125a8b`.
5. **Major #5 (`renderResidualWhiskerSvg` printing `"No experimental reference"` on 373/373 rows)**:
   - Replaced `renderResidualWhiskerSvg(e)` in `dashboard/src/html/client-app.js` with a **Theory-Bound Interval Strip** (`emp-interval-strip`) parsing `e.theory_bound` (`[lo, hi]`, `(lo, hi)`, `(lo, inf)`, `(-inf, hi]`) relative to `e.value ± e.uncertainty` and `e.pass`, returning `''` cleanly when `e.theory_bound` is absent (such as `{ value, uncertainty }` calls) or prose-only.
   - Verified across all **373** rows of `data/experiment-benchmark.json`: `370` interval strips rendered, `3` prose-bound rows returning `''`, `0` rows printing `"No experimental reference"`, and `0` rows printing invented `z = 0.00`.
6. **Major #6 (`shell.js` breaking `tests/import-overlay-regression.js` in pure VM context)**:
   - Implemented `_pureAssetHash16(s)` in `dashboard/src/html/shell.js` using 100% pure ECMAScript (`String.prototype.charCodeAt`, `Math.imul`, and bitwise arithmetic; zero `TextEncoder`, `Buffer`, `crypto`, or `require` globals) for unbundled VM/Node contexts where `__BUILD_SPA_*_HASH__` esbuild defines are absent.
   - Verified `node tests/import-overlay-regression.js` (`2/2` drawable imports) and `node tests/import-overlay-regression.js --local` (`1507/1507` drawable imports) exit `0`.

### Minor Findings (1–8) & Suite Regressions

1. **Minor #1 (`labs/page.js` `UniformAreaLaw` hypotheses)**:
   - Removed `"frustration-free"` from Lab 02; stated `UniformAreaLaw`'s exact hypotheses from `GridAreaLaw.lean` (`IsGridHamiltonian H`, `UniqueGround H ψ`, `FullSystemGap H Δ` with `0 < Δ`).
2. **Minor #2 (`scripts/validate-dashboard-js.js` truthfulness & bundled-worker Layer 2 gate)**:
   - Added Check 11 to `scripts/validate-dashboard-js.js` parsing `/labs` file paths and declaration pills, verifying each declaration exists as a real `theorem`/`lemma`/`def`/`abbrev`/`structure` in the cited `.lean` file, failing closed if any `"Proved"` pill appears in `.vacuous-truth-report.json`, `.conditional-form-report.json`, or `.axiom-closure-census.json` (`sorryAx` / user axioms), verifying `#window-scene` in `spectral-gap.html` carries no `data-lean-decl`, replaying `renderResidualWhiskerSvg` over all 373 `data/experiment-benchmark.json` rows, and invoking the bundled `dashboard/dist/index.js` worker on `GET /` to verify Layer 2 receives the full 2.04 MB inline main `<script>` while subroutes (`/live`, `/progress`, etc.) use external immutable `/assets/app.<hash>.js`.
3. **Minor #3 (`tests/test-dashboard-labs-and-fixes.mjs` fail-closed browser requirement)**:
   - Made `tests/test-dashboard-labs-and-fixes.mjs` exit `1` when Puppeteer/Chrome is unavailable unless `--allow-no-browser` is explicitly passed.
4. **Minor #4 (`dashboard/src/argon/fallback.js` kernel-pure percentage truncation)**:
   - Replaced `Math.round` with `(Math.floor(pct * 10) / 10).toFixed(1)` so `996 / 1000` formats as `99.6%` rather than `100%`.
5. **Minor #5 (`dashboard/src/results/page.js` `buildHonestyPrismHtml`)**:
   - Replaced nonexistent `.sorry-db` keys with genuine `catalogue.json` fields (`status`, `sorry_count`, `trust_note`, `kind`, `lines`).
6. **Minor #6 (`labs/page.js` Creutz/Pauli-Jordan/`lorentzSquare` & `spectral-gap.html` Plot A)**:
   - Aligned Lab 02 Creutz badge/note with `su2WilsonExpectation` and `wilsonLoop_area_law_bound`; explicitly labeled Lab 04's spacelike curve as a 1+1D massive Klein-Gordon `K_0(m r)` illustration distinct from the 3+1D `PauliJordan.lean` / `ScalarMassShell.lean` proofs; wrote `lorentzSquare x = -(x 0)^2 + ∑ i : Fin 3, (x i.succ)^2`; removed `data-lean-decl="proj_Ioo_eq_zero_of_off_spectrum"` from `#window-scene` ("System A") in `dashboard/src/html/spectral-gap.html`.
7. **Minor #7 (`tests/node-inspect-regression.js` `diagSeen` dropping to `0`)**:
   - Updated `renderDetail()` in `dashboard/src/html/client-app.js` to mount all four tab panes (`overview`, `formal`, `evidence`, `dependencies`) in the DOM with `style="display:none"` on inactive panes and `.detail-diagnostics` on `wrapDiagnostics`, switching pane visibility in `setDetailTabFromBtn()`. `node tests/node-inspect-regression.js` now reports `nodes: 644 · rendered: 644 · pillar-links seen: 197 · diagnostics-collapse seen: 643`.
8. **Minor #8 (`dashboard/src/atlas/main.js` s879 nerve panel)**:
   - Replaced loose substring matching with exact canonical module lookup for s879's 3 roots (`Information/Foundations.lean`, `Quantum/Entanglement/Core.lean`, `Computation/Complexity/TimeSpace.lean`) and 3 pairwise overlap bridges (`Foundations/QuantumInformation/HolevoBound.lean`, `Foundations/Thermodynamics/LandauerLaw.lean`, `Foundations/Information/Algorithmic/LevinUniversalSearch.lean`).
9. **Additional regressions caught and fixed across the existing dashboard browser suites**:
   - `dashboard/src/styles/design-system.js`: Inline row layout for `.pp-header .pp-header-title` at `min-width: 1181px` so `#header` stays `113px <= 125px` across all desktop widths in `tests/dashboard-observatory.mjs`.
   - `dashboard/src/html/progress.js`: Added `overflow-wrap: anywhere` to `.pp-observatory` so long identifiers/SHAs in `.po-session-records` do not overflow at `320px` in `tests/progress-browser.js`.
   - `dashboard/src/atlas/main.js`: Rendered `createInspect` for `?focus=` deep links in no-WebGL fallback (`fail()`) so `/atlas?focus=d:PhysProof.stones_theorem_unconditional` opens `#atlas-inspect` even when WebGL2 is unavailable (`tests/progress-browser.js`).
   - `dashboard/src/html/client-app.js`: Synchronized `history.pushState` and `renderHeader()` on compact-tier Live sub-view taps so `tests/session-continuity-browser.js` immediately observes `panel=activity`.

## Owned & Modified Paths

All modified/added files lie strictly within claimed scopes:
- `META/gemini-dashboard-observatory-and-labs-v2-2026-11-13/report.md`
- `dashboard/esbuild.config.mjs`
- `dashboard/package.json`
- `dashboard/src/api/cors.js`
- `dashboard/src/api/routes.js`
- `dashboard/src/argon/app.js`
- `dashboard/src/argon/fallback.js`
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
- `dashboard/src/labs/page.js`
- `dashboard/src/lib/glossary-palette.js`
- `dashboard/src/lib/http.js`
- `dashboard/src/lib/satellite-chrome.js`
- `dashboard/src/lib/site-registry.js`
- `dashboard/src/results/glyphs.js`
- `dashboard/src/results/page.js`
- `dashboard/src/results/runtime.js`
- `dashboard/src/results/style.js`
- `dashboard/src/styles/base.js`
- `dashboard/src/styles/design-system.js`
- `dashboard/src/styles/responsive.js`
- `scripts/validate-dashboard-js.js`
- `tests/test-dashboard-labs-and-fixes.mjs`

## Validation Evidence

Executed inside `/home/mischa/projects/PhysProof/.worktrees/gemini-dashboard-observatory-and-labs-v2-2026-11-13`:

- `npm --prefix dashboard run build` (full prebuild + esbuild bundle; unclaimed prebuild-regenerated `unified-validation.json`, `glossary.js`, `dashboard-glossary.md` restored afterward and re-bundled with `SKIP_PREBUILD=1 npm --prefix dashboard run build` so working tree touches only claimed scopes) — **exit 0**
- `node scripts/validate-dashboard-js.js` — **exit 0** (`SPA inline scripts: V8 syntax OK (4 scripts, 2,071,239 chars; Layer 2 main inline script 2,043,240 chars)`, `Truthfulness & /labs gate: 15 Lean files & 40 pill declarations verified pure/non-vacuous, interval strip clean`, `Build output: no known bad patterns; bundled worker GET / serves full inline main <script> OK`)
- `PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable node tests/import-overlay-regression.js` — **exit 0** (`rendered 2/2 drawable imports`)
- `PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable node tests/import-overlay-regression.js --local` — **exit 0** (`rendered 1507/1507 drawable imports; 12 critical segments`)
- `PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable npm --prefix dashboard run test:labs` — **exit 0** (`8/8` groups passed including Headless Chrome E2E across `/`, `/live`, `/progress`, `/growth`, `/axiom-simulator`, `/papers`, `/results/:slug`, `/chsh`, `/darwinism`, `/explain/spectral-gap`, `/atlas`, and `/labs`; also verified fail-closed exit `1` when Chrome is absent without `--allow-no-browser`, and exit `0` with `--allow-no-browser`)
- `PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable node tests/node-inspect-regression.js` — **exit 0** (`nodes: 644 · rendered: 644 · pillar-links seen: 197 · diagnostics-collapse seen: 643`)
- Existing dashboard JS & browser regression suites — **all exit 0**:
  - `atlas-budget-agreement.mjs`, `atlas-format-roundtrip.mjs`, `atlas-api-compat.mjs`, `render-md-escaping.mjs`, `atlas-camera.mjs`, `atlas-spatial.mjs`, `atlas-state.mjs`, `atlas-gloss-terms.mjs`, `argon-decode.mjs`, `atlas-verdict.mjs`
  - `dashboard-etag-revalidation.mjs`, `dashboard-write-guards.mjs`, `dashboard-api-headers.mjs`, `dashboard-worker-memos.mjs`, `heartbeats-post-cap.mjs`, `heartbeats-summary.mjs`, `heartbeat-loading.mjs`
  - `spa-client-regressions.mjs`, `lean-refs-resolution.mjs`, `dashboard-reader-freshness.mjs`, `paper-currentness.mjs`, `validation-report-test.mjs`, `physics-metrics-ui.mjs`, `dashboard-surfaces.mjs`, `validation-as-proof-test.js`
  - `result-pages.mjs`, `result-pages-browser.mjs`, `research-explainers.mjs`, `research-journal.mjs`, `live-graph-truthfulness.mjs`
  - `dashboard-observatory.mjs`, `spa-header-browser.mjs`, `spa-a11y-browser.mjs`, `glossary-tooltips.mjs`, `glossary-tooltips-pages.mjs`
  - `atlas-render.mjs` (`63/65` checks passed, `2` soft, `0` failed), `atlas-frontier.mjs`, `atlas-navigation.mjs`
  - `progress-api.mjs`, `progress-rendering.js`, `progress-browser.js`, `roadmap-api.mjs`, `roadmap-rendering.js`
  - `session-continuity-api.mjs`, `session-continuity-rendering.js`, `session-continuity-browser.js` (normal + `CONTINUITY_CAPSULE_ONLY=1`)
  - `search-index-shards.mjs`, `header-stats-regression.mjs`, `js-source.mjs`, `svg-style-isolation.js`

## Integrator Notes

1. **Optional `Makefile` wiring**: `scripts/validate-dashboard-js.js` already runs automatically via `make validate-js` and deploy. If desired after Wave 6 `Makefile` integration, the integrator may optionally add `PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable npm --prefix dashboard run test:labs` to `make test-dashboard`.
2. **Canonical generated data files (untouched)**: On `origin/main` (`957c125a8b`), `python3 tests/test-unified-validation.py` and `node tests/glossary-generation.mjs` report pre-existing staleness in `dashboard/src/data/unified-validation.json` and `dashboard/src/html/glossary.js` from recent Lean merges; as a worker, this branch leaves canonical generated stores untouched for integrator regeneration.
