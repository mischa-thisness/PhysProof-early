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

## Errata to Commit `5ed7c2813c` Message

Commit `5ed7c2813cb7323ca42efd6e15e0dcee5d24967e` landed the verified code and tests on disk, but its commit message (and initial draft of this receipt) misnumbered the four `/labs` tabs and described several declarations from memory rather than from `dashboard/src/labs/page.js`. No code in `dashboard/`, `scripts/`, or `tests/` had those errors; the exact ground-truth Lab indices, `.lean` paths, and declarations in `dashboard/src/labs/page.js` are:

- **Lab 01 (`#wilson-plaquette`) — Constructive Lattice Gauge Theory ("Wilson SU(N) Plaquette Action & Activated Gibbs Weight")**:
  - `PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean`: `PhysProof.WilsonGibbs.plaqAction_nonneg`, `PhysProof.WilsonGibbs.plaqAction_le_two`, `PhysProof.WilsonGibbs.exp_neg_wilsonGibbsAction_eq_prod`, `PhysProof.WilsonGibbs.plaqAction_activation_bounds`, `PhysProof.WilsonGibbs.su2_anchor_plaqAction_one`, `PhysProof.WilsonGibbs.su2_anchor_plaqAction_centerFlip`, `PhysProof.WilsonGibbs.su2_anchor_activation_extremes` (7 `proved` pill declarations).
  - `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean`: `PhysProof.Constructive.wilsonAction_gauge_invariant`, `PhysProof.Constructive.creutzRatio_areaLaw` (2 `proved` pill declarations).
  - Prose scope disclosure cites `PhysProof/Targets/YangMillsMassGap.lean` (`PhysProof.yang_mills_existence_and_mass_gap_unconditional`, axiom-discharged via `PhysProof.constructive_yang_mills_existence_axiom`).
- **Lab 02 (`#pauli-jordan-lightcone`) — Free Relativistic Quantum Field Theory (`3+1D ℝ⁴`) ("Pauli–Jordan Causal Lightcone & Smeared Scalar Locality")**:
  - `PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean`: `PhysProof.PauliJordan.lorentzSquare_coordinates`, `PhysProof.PauliJordan.timeKernel_eq_zero_of_closedBall`, `PhysProof.PauliJordan.distribution_eq_zero_of_spacelike`, `PhysProof.PauliJordan.im_massShell_inner_eq_zero_of_spacelike` (4 `proved` pill declarations).
  - `PhysProof/Physics/QFT/FreeField/FreeScalarLocality.lean`: `PhysProof.freeScalarField_locality_constructed`, `PhysProof.freeScalarField_locality_compact_control` (2 `proved` pill declarations), plus prose scope citations of `PhysProof/Physics/QFT/FreeField/ScalarField.lean` and `PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean`.
- **Lab 03 (`#quantum-darwinism`) — Quantum Information & Emergence of Objectivity ("Classical Broadcast (General N) vs Fixed N = 2 Quantum GHZ & Bell Witnesses")**:
  - `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean`: `PhysProof.QuantumDarwinism.redundancy_le_of_capacity`, `PhysProof.QuantumDarwinism.objectivity_finite_in_bounded_region`, `PhysProof.QuantumDarwinism.broadcastQubit_plateau`, `PhysProof.QuantumDarwinism.broadcastQubit_full_env_ceiling`, `PhysProof.QuantumDarwinism.broadcastQubit_redundancy` (5 `proved` pill declarations).
  - `PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean`: `PhysProof.QuantumDarwinism.redundancy_le_of_capacity_classical`, `PhysProof.QuantumDarwinism.bellPair_mutualInfo`, `PhysProof.QuantumDarwinism.bellPair_saturates_capacity`, `PhysProof.QuantumDarwinism.capacity_constant_lt_two_fails` (4 `proved` pill declarations).
  - `PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean`: `PhysProof.QuantumDarwinism.casBroadcast_plateau`, `PhysProof.QuantumDarwinism.casBroadcast_ceiling_eq_S`, `PhysProof.QuantumDarwinism.casBroadcast_redundancy` (3 `proved` pill declarations).
  - `PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean`: `PhysProof.QuantumDarwinism.synergy_I_proper`, `PhysProof.QuantumDarwinism.synergy_redundancy` (2 `proved` pill declarations).
  - `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastQuantumCriterion.lean`: `PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.mutualInfo_zero_iff_product`, `PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.quantum_sbs_iff_perfect_readout` (2 `proved` pill declarations).
- **Lab 04 (`#grid-isoperimetry`) — Discrete Geometry & Many-Body Entanglement Frontier ("2D Grid Isoperimetry vs Open Gapped Area-Law Target")**:
  - `PhysProof/Physics/Quantum/GridEntropy.lean`: `PhysProof.GridQuantumState.vonNeumannEntropy_le_volume`, `PhysProof.GridQuantumState.vonNeumannEntropy_le_compl_volume` (2 `proved` pill declarations).
  - `PhysProof/Targets/GridIsoperimetry/Core.lean`: `PhysProof.GridAreaLaw.two_mul_min_card_le_boundary_sq`, `PhysProof.GridAreaLaw.vonNeumannEntropy_le_half_log_boundary_sq`, `PhysProof.GridAreaLaw.eq_empty_or_eq_univ_of_boundary_eq_zero`, `PhysProof.GridAreaLaw.isoperimetry_equality_two_by_two` (4 `proved` pill declarations; edge-cut helper also references `PhysProof.GridAreaLaw.boundary`).
  - `PhysProof/Targets/GridAreaLaw.lean`: `PhysProof.GridAreaLaw.corner_boundary`, `PhysProof.GridAreaLaw.UniformAreaLaw`, `PhysProof.GridAreaLaw.uniform_area_law_unconditional` (3 declarations under the `OPEN (sorry)` pill).
- **Exact `/labs` citation totals**: `15` `.lean` files (`12` in `<li class="labs-decl-item">` pills + `3` in prose scope disclosures) and `40` pill declarations (`<code class="decl-fqn">`: `37` under `proved` pills + `3` under the `open` pill), plus `3` prose/comment `PhysProof.*` references (`PhysProof.GridAreaLaw.boundary`, `PhysProof.yang_mills_existence_and_mass_gap_unconditional`, `PhysProof.constructive_yang_mills_existence_axiom`) = `43` unique `PhysProof.*` identifiers total.

## Closure of All 14 Reviewer Findings

### Blocking & Major Findings (1–6)

1. **Blocking #1 (`/labs` Lab 03 Quantum Darwinism vacuous theorem & field accessor)**:
   - Removed `PhysProof.QuantumDarwinism.SpectrumBroadcastStructure` (`structure`), `PhysProof.QuantumDarwinism.quantumDiscord_nonneg` (flagged in `.vacuous-truth-report.json` for proving `0 ≤ 0`), and `PhysProof.QuantumDarwinism.sbs_characterization` (`exact sbs.orthogonal_supports` field projection) in `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean` from `"Proved"` pills in `dashboard/src/labs/page.js`.
   - Replaced that pill item with verified, non-vacuous, non-projection, pure-kernel theorems in `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastQuantumCriterion.lean`: `PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.mutualInfo_zero_iff_product` and `PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.quantum_sbs_iff_perfect_readout` (`"Proved · I(A:B)=0 ↔ product & 3-fragment cq-state SBS ↔ perfect readout"`).
2. **Major #2 (`/labs` Lab 03 general-`N` GHZ overclaim)**:
   - Removed every claim that a general-`N` quantum GHZ theorem is proved in Lean. Renamed and scoped Lab 03 (`#quantum-darwinism`) to **"Classical Broadcast (General N) vs Fixed N = 2 Quantum GHZ & Bell Witnesses"**.
   - General-`N` interactive sliders remain enabled only for the proved general-`N` setups (`PhysProof.QuantumDarwinism.casBroadcastSetup` in `PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean` and `PhysProof.QuantumDarwinism.synergyBroadcastSetup` in `PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean`). Selecting `ghz2` locks `(N = 2, δ = 1/2, L = 1.0 S(ρ_S))` with `(fixed in Lean)` labels matching `PhysProof.QuantumDarwinism.broadcastQubitSetup` (`PhysProof.QuantumDarwinism.broadcastQubit_plateau`, `PhysProof.QuantumDarwinism.broadcastQubit_full_env_ceiling`, `PhysProof.QuantumDarwinism.broadcastQubit_redundancy` in `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean`).
3. **Major #3 (`/labs` Lab 03 Bell-witness curve, note & numeric readouts)**:
   - Fixed the `bell2` preset (`PhysProof.QuantumDarwinism.bellPairSetup` in `PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean`) to lock `(N = 2, δ = 0, L = 0.5 S(ρ_S))` with `(fixed in Lean)` labels and compute every SVG point and live readout directly from `PhysProof.QuantumDarwinism.bellPair_mutualInfo` (`I(S:F_k) = k · S(ρ_S)` → `0, S, 2S`), saturating `R_0 = 2NL/S = 2` (`PhysProof.QuantumDarwinism.bellPair_saturates_capacity` and `PhysProof.QuantumDarwinism.capacity_constant_lt_two_fails`, contrasted with `PhysProof.QuantumDarwinism.redundancy_le_of_capacity_classical`).
4. **Major #4 (4 sharded `GridIsoperimetry` declarations moved to `Core.lean`)**:
   - Updated all 4 moved declaration file paths (`PhysProof.GridAreaLaw.two_mul_min_card_le_boundary_sq`, `PhysProof.GridAreaLaw.vonNeumannEntropy_le_half_log_boundary_sq`, `PhysProof.GridAreaLaw.eq_empty_or_eq_univ_of_boundary_eq_zero`, `PhysProof.GridAreaLaw.isoperimetry_equality_two_by_two`) from `PhysProof/Targets/GridIsoperimetry.lean` to `PhysProof/Targets/GridIsoperimetry/Core.lean` in `dashboard/src/labs/page.js`, `dashboard/src/html/research-explainers.js`, and `tests/test-dashboard-labs-and-fixes.mjs`. Verified all `15` `.lean` files and all `43` `PhysProof.*` identifiers (`40` pill declarations + `3` prose references) on `/labs` exist on disk at `957c125a8b`.
5. **Major #5 (`renderResidualWhiskerSvg` printing `"No experimental reference"` on 373/373 rows)**:
   - Replaced `renderResidualWhiskerSvg(e)` in `dashboard/src/html/client-app.js` with a **Theory-Bound Interval Strip** (`emp-whisker-svg emp-bound-strip`) parsing `e.theory_bound` via `_parseTheoryBoundInterval` (`[lo, hi]`, `(lo, hi)`, `(lo, inf)`, `(-inf, hi]`) relative to `e.value ± e.uncertainty` and `e.pass`, returning `''` cleanly when `e.theory_bound` is absent (such as `{ value, uncertainty }` calls) or prose-only.
   - Verified across all **373** rows of `data/experiment-benchmark.json`: `370` interval strips rendered, `3` prose-bound rows returning `''`, `0` rows printing `"No experimental reference"`, and `0` rows printing invented `z = 0.00`.
6. **Major #6 (`shell.js` breaking `tests/import-overlay-regression.js` in pure VM context)**:
   - Implemented `_pureAssetHash16(s)` in `dashboard/src/html/shell.js` using 100% pure ECMAScript (`String.prototype.charCodeAt`, `Math.imul`, and bitwise arithmetic; zero `TextEncoder`, `Buffer`, `crypto`, or `require` globals) for unbundled VM/Node contexts where `__BUILD_SPA_JS_HASH__` / `__BUILD_SPA_CSS_HASH__` esbuild defines are absent.
   - Verified `node tests/import-overlay-regression.js` (`2/2` drawable imports) and `node tests/import-overlay-regression.js --local` (`1507/1507` drawable imports) exit `0`.

### Minor Findings (1–8) & Suite Regressions

1. **Minor #1 (`labs/page.js` Lab 04 `UniformAreaLaw` hypotheses)**:
   - Removed `"frustration-free"` from Lab 04 (`#grid-isoperimetry`); stated `PhysProof.GridAreaLaw.UniformAreaLaw`'s exact hypotheses from `PhysProof/Targets/GridAreaLaw.lean` and `PhysProof/Physics/Quantum/GridState.lean` (`PhysProof.GridQuantumState.IsGridHamiltonian`, `PhysProof.GridQuantumState.UniqueGround`, and `PhysProof.GridQuantumState.FullSystemGap` with `0 < Δ`).
2. **Minor #2 (`scripts/validate-dashboard-js.js` truthfulness & bundled-worker Layer 2 gate)**:
   - Added `checkTruthfulnessAndLabs()` (Check 11) and async `checkBuiltWorker()` to `scripts/validate-dashboard-js.js`: parses all `15` `/labs` `.lean` paths, `40` pill declarations, and `3` prose `PhysProof.*` references; verifies each `"Proved"` pill is a non-projection `theorem`/`lemma` absent from `.sorry-db` open/vacuous entries, `.vacuous-truth-report.json`, `.proof-kind-summary.json`, `.conditional-form-report.json`, `.axiom-closure-census.json`, and `.axiom-discharge-report.json`; verifies `#window-scene` in `dashboard/src/html/spectral-gap.html` carries no `data-lean-decl`; replays `renderResidualWhiskerSvg` over all `373` `data/experiment-benchmark.json` rows; and invokes the bundled `dashboard/dist/index.js` worker on `GET /` to verify Layer 2 receives the full `2,043,240`-char inline main `<script>` while subroutes (`/live`, `/progress`, etc.) use external immutable `/assets/app.<hash>.js`.
3. **Minor #3 (`tests/test-dashboard-labs-and-fixes.mjs` fail-closed browser requirement)**:
   - Made `tests/test-dashboard-labs-and-fixes.mjs` exit `1` when Puppeteer/Chrome is unavailable unless `--allow-no-browser` is explicitly passed, and checked Lean declaration kinds, headers, and honesty stores in addition to names.
4. **Minor #4 (`dashboard/src/argon/fallback.js` kernel-pure percentage truncation)**:
   - Replaced `Math.round` with `(Math.floor(((100 * pureCount) / thmCount) * 10) / 10).toFixed(1)` (emitting `'100'` only when `pureCount === thmCount`) so `996 / 1000` formats as `99.6%` rather than `100%`.
5. **Minor #5 (`dashboard/src/results/page.js` `buildHonestyPrismHtml`)**:
   - Replaced nonexistent `.sorry-db` lookups on `/results/:slug` with genuine catalogue result fields (`result.role`, `result.domain`, `result.scope`, `result.nonClaims`, `result.machineEvidence?.status`, `result.semanticReview?.status`, `result.workflow?.status`, `result.declarations`, and `result.empirical`).
6. **Minor #6 (`labs/page.js` Lab 01 Creutz / Lab 02 Pauli–Jordan & `lorentzInner` / `spectral-gap.html` Plot A)**:
   - Aligned Lab 01's `PhysProof.Constructive.creutzRatio_areaLaw` pill badge to `"Proved · Gauge invariance & exact area-law Creutz identity χ = σ"` with explicit scope disclosure; wrote Lab 02's exact Lean quadratic form `lorentzInner (WithLp.ofLp (x - y)) (WithLp.ofLp (x - y)) = -(x 0 - y 0)^2 + (x 1 - y 1)^2 + (x 2 - y 2)^2 + (x 3 - y 3)^2 > 0` matching `PhysProof.PauliJordan.lorentzSquare_coordinates` and explicitly separated Lab 02's right-hand `J₀(m√(Δt² − |Δx|²))` **1+1D toy illustration** from the **3+1D (`ℝ⁴`)** spatial-energy-ball proof in `PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean`; removed `data-lean-decl` from `#window-scene` ("System A") in `dashboard/src/html/spectral-gap.html` while retaining the 4 verified foundation pins (`PhysProof.BorelPVM.proj_Ioo_eq_zero_of_off_spectrum`, `PhysProof.BorelPVM.local_proj_zero_of_resolvent`, `PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum`, `PhysProof.UnboundedOperator.diagPVM_hasMassGap`).
7. **Minor #7 (`tests/node-inspect-regression.js` `diagSeen` dropping to `0`)**:
   - Updated `renderDetailTabContent()` and `window.setDetailTab()` in `dashboard/src/html/client-app.js` to mount all four panes (`overview`, `proofs`, `lineage`, `diagnostics`, with `details.detail-diagnostics` wrapped by `wrapDiagnostics`) in the DOM with `style="display:none"` on inactive panes. `node tests/node-inspect-regression.js` now reports `nodes: 644 · rendered: 644 · pillar-links seen: 197 · diagnostics-collapse seen: 643`.
8. **Minor #8 (`dashboard/src/atlas/main.js` s879 nerve panel)**:
   - Replaced loose substring matching and `"6 hub modules"` wording with exact canonical module lookup for the 3 roots (`PhysProof.Analysis.Measure.Cylindrical`, `PhysProof.Foundations.ConstructorTheory.InformationMedium`, `PhysProof.Wheeler.Discreteness`) and 3 pairwise overlaps (`PhysProof.Linter`, `PhysProof.Util.AssertPureKernel`, `PhysProof.Foundations.ItFromBit.Brainfuck`) from `PhysProof/Foundations/Metatheory/LiveImportHollow.lean`.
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

- `python3 /home/mischa/projects/PhysProof/.worktrees/gemini-lint-records-namespace-v2-2026-11-13/scripts/lint-name-existence.py --root /home/mischa/projects/PhysProof/.worktrees/gemini-dashboard-observatory-and-labs-v2-2026-11-13 --check-records META/gemini-dashboard-observatory-and-labs-v2-2026-11-13/report.md` — **exit 0** (`0` fabricated citations)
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
