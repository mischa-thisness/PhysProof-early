# The Heritable Whole — media contract

These original figures accompany the conceptual paper. They use analytical models, hypothetical assay values, and an abstract copying rule. They contain no new experimental measurements, BFF interpreter, simulator reproduction, empirical fit, or new Lean proof claim.

## Integration

The parent publication builder inserts the four `media.html` fragments between their `<!-- MEDIA:name:start -->` and `<!-- MEDIA:name:end -->` markers. Replace each `<!-- INLINE:filename.svg -->` with the UTF-8 contents of `figures/filename.svg`, inline `media.css` once and `media.js` once. All necessary explanatory graphics then work offline, including print and JavaScript-disabled views. SVG download links may remain local asset links or be rewritten to data URLs by the standalone publication builder.

| Fragment | Figure number | Element ID | Purpose |
|---|---|---|---|
| `causal-map` | 1 | `fig-causal-map` | Distinct discovery, population, integration and transmission estimands |
| `replication` | 2 | `fig-replication` | Exact-copy counterexample to necessary per-genotype complexity growth |
| `integration` | 3 | `fig-integration` | Factorial interaction versus controlled loss, rescue and transmission |
| `discovery-takeover` | 4 | `fig-discovery-takeover` | Independent first-discovery and post-introduction clocks |

The file order of the fragments is immaterial; the manuscript places them in the numbered order above. CSS is scoped to `.hw-figure`; JS uses `hw-` prefixed controls. Each fragment must appear once. Repeated static SVGs have no IDs, so their no-JavaScript and print copies do not duplicate document IDs. Initialization is automatic and idempotent. If inserted after page load, call `window.PP_HERITABLE.init()` once after insertion.

Each downloadable figure has a recomposed portrait `.mobile.svg` twin. The causal map uses its twin on narrow screens. Interactive charts stack vertically; the copier has separate wide and narrow layouts. No-JavaScript views use the portrait static figures below 650 px. Print uses fixed, explicitly illustrative default values rather than silently freezing whichever settings the reader last chose.

## Mathematical and semantic contract

Figure 1 represents a conditional population process and independent assay branches. It is not an obligatory temporal ladder. The arrows from the population branch to the lower panels mean selection of an assay candidate, not a demonstrated evolutionary cause.

Figure 2 stipulates an external exact-copy rule for `A C G T`. Operations read and write four symbols, commit an offspring, then prepare another recipient. The parent is preserved. Only committed offspring count toward abundance. Three cycles yield four complete individuals and one genotype. Any fixed measure evaluated on the unchanged genotype remains constant; the visual does not estimate Kolmogorov complexity. External copying machinery and resources are supplied. The sequence is an illustration of a countermodel, not an autonomous living system.

Figure 3 defines:

- `η = Q11 − Q10 − Q01 + Q00`, the interaction contrast on the chosen additive scale.
- `L = Qintact − Qseparated` and `R = Qreassembled − Qseparated`.
- `H_g`, the supplied probability that the descendant selected by a prespecified lineage-sampling rule satisfies function and loss/rescue criteria at the chosen generation after declared bottlenecks. Extinct lineages count as failures; intermediate assay positivity is not required.
- `H_g^null`, supplied retention under a transmission-ablation intervention that replaces or scrambles inherited state at matched environment and resource budget.
- `ΔH = H_g − H_g^null`, measured in percentage points in the controls.

All outcomes are hypothetical user choices. The common 0–100 performance scale is 100 times the paper's score in [0,1]. Separation keeps both components and the total budget, with a prespecified pooled or summed readout; factorial absences receive resource-matched replacements. Sham performance within five score points of intact performance is the stated illustrative handling criterion. The status compares `Qintact ≥ q*`, `L ≥ ε`, `R ≥ δ`, `H_g ≥ p*`, strict `ΔH > margin`, the sham criterion, and a user-declared hypothetical baseline-viability assumption. These numerical comparisons do not supply statistical inference or prove biological integration. A low null caused by general viability damage cannot identify inheritance of the nominated dependency. Stronger attribution requires selective ablation, sham treatment, and restoration of the nominated transmitted information, while measuring baseline copying and an independent function in every assigned arm. Changing assay thresholds requires re-estimating H and its null; the live H values remain separately supplied. A preset demonstrates dependence with negative η; another demonstrates persistence without an inherited contribution beyond the null. A finite generation horizon does not establish indefinite persistence, and present-day intervention results do not reconstruct evolutionary origin.

Figure 4 uses the constant-hazard first-discovery CDF `1 − exp(−λt)` and the logistic seeded-population fraction `[1 + (1/x0 − 1)exp(−rs)]⁻¹`. Search time `t` starts when search begins. Population time `s` starts at a supplied seeded introduction. The scrubber applies the same elapsed duration to separate origins. The curves are not one measured timeline. Discovery excludes detection error and changing hazard; population growth excludes stochastic extinction, resource feedback, mutation and evolving growth rate.

## Public numerical interface

`window.PP_HERITABLE` exposes pure functions for independent checks:

| Function | Inputs and result |
|---|---|
| `discoveryProbability(lambda, time)` | Finite nonnegative hazard and time → probability in [0,1] |
| `populationFraction(rate, seed, time)` | Finite rate, seed in (0,1], finite nonnegative time → fraction in [0,1]; stable log-odds evaluation |
| `timeToHalf(rate, seed)` | First nonnegative time with population fraction ≥ 0.5; 0 for seed ≥ 0.5; Infinity if unreachable |
| `interactionContrast(q00,q10,q01,q11)` | Finite outcomes → exact arithmetic contrast |
| `integrationProfile(intact,separated,reassembled,retention)` | Finite outcomes and retention in [0,1] → `{loss,rescue,retention}` |
| `copyState(operation)` | Integer 0…30 → parent/offspring payloads, phase, symbol, written count, complete abundance, genotype count and completion state |
| `init()` | Idempotent DOM binding |

Invalid numerical domains throw `RangeError`. The DOM rejects empty, nonnumeric and out-of-range number controls with a visible message. No third-party JavaScript, network request, persistent storage or analytics is required.

## Access and motion

Controls use native labels, buttons and range/number inputs with keyboard behavior. Figures have visible captions and SVG title/description text. Inputs announce a debounced summary; autoplay never occurs. User-started playback announces completed offspring rather than every timer tick. Play/pause, step, reset and replay are available. Playback pauses when the document is hidden or the figure leaves the viewport, and when reduced-motion preference changes. Reduced-motion mode has no transitions and uses slower discrete user-requested playback. Each interactive figure also has a complete fixed print explanation.

## Validation performed

The following local checks passed on 2026-10-09:

- `node --check Papers/heritable-whole/media.js`.
- Node assertions on zero hazard, zero elapsed time, positive/zero/negative growth, seed boundaries, extreme growth arguments, the analytic half-share time, a negative-interaction dependence example, rejected invalid domains, and all 31 copy states. Parent preservation, exact offspring prefixes, commit-only abundance and one distinct genotype were checked for every state.
- `python3 scripts/smoke-session-svg.py --strict --require-sketch --require-contrast Papers/heritable-whole/figures/*.svg`: **8 SVG(s) clean**.
- Chromium/Playwright component checks on presets, independent model controls, negative η, failed retention, transmission-ablation failure, sham confounding, invalid input, exact inclusive threshold boundaries, minimum intact function, unmatched null viability, copying read/write/commit, reset, play and off-screen pause.
- Component layouts at 360, 650 and 1200 px: no horizontal document overflow; visible SVG text remains inside its viewBox. Desktop and 360 px rendered screenshots were visually inspected.
- Print exposes the three fixed interactive-figure fallbacks and hides the interactive panels; no-JavaScript mobile exposes all three portrait fallbacks. Reduced-motion loading leaves the copier at operation zero. No browser JavaScript errors occurred.

These checks concern the component preview. Publication assembly, whole-paper layout, deployment and live-byte verification remain the coordinator's integration checks. The explicit parameter values are illustrations; successful UI and arithmetic tests provide no experimental validation of the paper's hypotheses.
