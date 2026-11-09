# Coherent cluster selector source review

Author: Codex component worker. Reviewed 2026-11-09 (America/Denver) in the parent's claimed worktree at source base `2111aff66de066fc0111abcd35f082055b9caace`. This record covers the illustration in `dashboard/src/results/cluster.js`. It is a source/JavaScript review, not a new Lean build, kernel replay, human mathematical review, integration or publication receipt.

## Exact source scope

`PhysProof.GridAreaLaw.threeBoxClusterCoherent_full_information_iff` in `PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean:87` quantifies over every `A : Finset (Vertex 3)`. `Vertex 3` is `Fin 3 × Fin 3` (`PhysProof/Physics/Quantum/GridState.lean:24`). There is no extra geometric condition and no adjustable probability parameter: the theorem uses a uniform prior over `Fin 2` and reductions of the specified normalized coherent plus/minus vectors.

Its exact criterion is:

```text
(1,2) ∈ A OR (1,1) ∈ A OR ((0,1) ∈ A AND (0,0) ∈ A)
```

The first branch says there exists a binary POVM with measured classical information `Real.log 2` nats (one bit). The companion `threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion`, at line 61, establishes zero information for every finite-outcome POVM when the criterion fails. A positive criterion does not make every measurement informative; the source includes an uninformative-POVM example at lines 133–135.

`threeBoxClusterConfiguration` (`GridThreeBoxClusterControls.lean:28`) fixes the five spectator bits to zero. The active-site names used by this theorem are F=(1,2), G=(1,1), H=(0,1), K=(0,0). These are distinct from the larger `threeBoxBellF/G/H/K` partition regions in `GridThreeBoxBellControls.lean`, whose F and K have cardinalities five and two. The component deliberately labels sites and coordinates, not those partition regions.

The fixed coherent vectors are defined at `GridThreeBoxClusterCoherentPair.lean:118` and `:122`. The browser does not simulate their density matrices, construct a measurement, or execute Lean. It illustrates the finite region criterion. No general graph-state, quantum-state recovery, error-correction, accessible-information supremum or empirical assertion is made.

## Component interface and controls

- `SUPPORTS = {F:32, G:16, H:2, K:1, HK:3}`. A bit at `3 * row + column` selects that vertex; row increases downward, column to the right, both starting at zero.
- `CLUSTER_SITES` contains nine immutable coordinate/bit/active-label entries.
- `classifyRegion(mask)` accepts integers 0 through 511 and returns `{mask, eligible, selected, witnesses}`. `selected` is a coordinate list; `witnesses` contains the met alternatives F, G, HK. Invalid inputs throw `RangeError` rather than silently truncating.
- `clusterHtml()` returns scoped HTML/CSS. `CLUSTER_JS` initializes it once. Its classifier is serialized from the same self-contained function; no external lexical binding is needed after minification.
- Nine independent native buttons have coordinate labels and `aria-pressed` state. Native keyboard activation, visible focus, minimum 44px controls, selected-state text, a polite atomic result region, responsive CSS grid, and a no-JavaScript explanation are supplied. Buttons remain disabled until initialization. No inline handler attributes, SVG, network request, URL mutation or ambient animation is used.
- Presets: empty, full, F, G, H, K, HK, and the six-site negative control `({F,G,H})ᶜ` from the source. The last has mask 461.

## Bounded checks run

`node --check dashboard/src/results/cluster.js` passed. `vm.Script(CLUSTER_JS)` passed. The existing `node scripts/validate-dashboard-js.js` passed with “All pre-deploy validation checks passed”.

An inline Node check independently compared all 512 masks with coordinate-set membership of the three source alternatives; it found 416 eligible regions and 96 zero-information regions. It checked invariance under toggling each of the five spectator bits. The count also follows combinatorially: among the 16 active-site choices, exactly three fail (F and G absent; HK equal 00, 01 or 10); multiplying by 32 arbitrary spectator choices gives 96 failures and 416 successes.

Explicit positive/negative controls checked:

| Mask | Region | Eligible |
|---|---|---|
| 0 | Empty | No |
| 511 | Full grid | Yes |
| 32 | F alone | Yes |
| 16 | G alone | Yes |
| 2 | H alone | No |
| 1 | K alone | No |
| 3 | H and K | Yes |
| 461 | Complement of F, G, H | No |
| 460 | All five spectators | No |

Invalid masks `-1`, `512`, `1.5`, `NaN`, `Infinity`, string `"3"` and `null` were rejected. HTML inspection found nine site controls, eight presets, and no inline event-handler attributes. These are JavaScript/UI checks, not additional mathematical proof credit. The parent owns the integrated build and browser/smoke tests, including the built/minified page.

## Source fingerprints

| File under `PhysProof/Targets/` | SHA-256 |
|---|---|
| `GridThreeBoxClusterCoherentRegionInformation.lean` | `9eb2235de476a32a2ba35942836227b2a10da966dcc5963172ffdac56991ec46` |
| `GridThreeBoxClusterCoherentRegionClassification.lean` | `44587d831729e8a377310305bb7e5b2fe1763f4fb3cca440ea22fa9ca7c66a9e` |
| `GridThreeBoxClusterControls.lean` | `3b509cce1af60dbc7d27e18b0e94571648a8125616a0f710eb1ba8698dd29c0b` |
| `GridThreeBoxClusterCoherentPair.lean` | `23ecc4d5796c0587c2cb2a6f7fb23ef4ec684a240cf30743389d269f7ba55588` |
