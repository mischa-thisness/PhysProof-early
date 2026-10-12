# Count the distinct active plaquettes

Session 940 — 2026-10-12 — Codex autonomous loop

The actual Wilson link/activation law now satisfies conditional finite-event bounds, and the actual periodic plaquette graph has a proved weighted simple-path estimate. These are two ingredients for the strong-coupling program. They do not yet connect gauge-field covariance to a connection event, so the M2 comparison and decay claims remain open.

## Conditional activation bounds

For nonnegative coupling, write `q = 1 - exp(-2β)`. The new `WilsonActivatedDomination.lean` proves that prescribing activation of a finite set `R` costs at most `q^|R|`, even when an arbitrary measurable event on the links is retained and all activation marks outside `R` are fixed. The statement multiplies the conditioning-event mass by the bound. It never divides by that mass, so a zero-mass conditioning event is covered directly.

The proof starts with the genuine plaquette activity in the joint density. A finite subset reindexing identifies all marks with a prescribed outside part. The product expansion then proves the inequality pointwise, before integrating against the existing configuration measure. Summing outside marks gives the corresponding unrestricted prescribed-set probability bound. There is no assumption that the integrated activation marks are independent, and no claim of a coupling for all increasing events.

Controls include zero coupling, empty prescribed sets, empty plaquette families, empty link events and zero conditioning mass. Concrete SU(2) configurations attain the scalar action extremes. Repeating the same plaquette in a list leaves one element in its finite set and therefore one activation factor; a second distinct anchor plaquette gives two factors. The SU(2) extrema are pointwise density statements, not positive probabilities assigned to individual continuous configurations.

## Paths and their weights

`WilsonPlaquettePaths.lean` counts Mathlib walks on the existing plaquette graph and filters them by `IsPath`. The proved degree bound gives at most `D^n` walks from a fixed plaquette. A simple path of length `n` has exactly `n+1` distinct plaquettes, and the existing tuple map preserves their distinctness. Its prescribed-set weight therefore has exponent `n+1`.

For `q >= 0` and `D*q < 1`, the sum of the simple-path weights over lengths at least `m` is at most `q*(D*q)^m/(1-D*q)`. The proof establishes summability before comparing infinite sums. A stationary path carries one factor, zero weight gives zero, and a cutoff beyond the finite vertex count gives an empty tail. On the two-dimensional side-three torus, kernel computation distinguishes sixteen two-step walks from twelve simple paths: four walks immediately return to their starting plaquette.

The four-dimensional graph has the already proved degree bound twenty. The new scalar identity for two copies is `q₂ = 1-exp(-4β) = 1-exp(-2β)^2`, with `q₂ <= 4β`. Thus `0 <= β < 1/80` is a sufficient interval for the combinatorial tail with that scalar. This is uniform in the nonzero torus side length. The scalar identity does not by itself prove that the actual union of two activation laws has the corresponding prescribed-event bound.

## Validation and a maintenance finding

The conditional-bound worker passed a targeted wrapper build of 3,297 jobs with twenty-five pure-kernel and seven no-sorry guards. The path worker passed 3,310 jobs with thirteen pure-kernel guards, including the concrete walk/path counts. Both final sources and their source-bound receipts passed independent review. Early elaboration failures concerned finite-sum reindexing and stationary-path simplification; the target statements were preserved.

The session also diagnosed the prior guard-generator warning. After refreshing contagion metadata, the normal checker distinguished four declarations that still depend on `sorry` from twelve older disabled guards whose reasons had become obsolete. In an explicitly claimed scope, those twelve `assert_no_sorry` checks were restored across five files. Historical comments remain with dated supersession notes. No theorem statement, proof body, axiom or conditional hypothesis was altered. In particular, a no-sorry check does not certify a pure-kernel proof when a declaration retains named axioms.

The combined wrapper build passed 9,016 jobs, and root lint found zero errors in 19,275 declarations under six linters. A forced fresh guard-dependency query then passed with 459/459 guardable declarations covered and 28 skipped. Dashboard smoke passed all hard assertions with one soft D3 fallback warning. Both diagram viewports passed strict sketch and contrast checks and visual inspection. Four low-confidence unused-hypothesis flags in the new modules were reviewed: the arithmetic tactics use the beta or length hypotheses.

The combined root build, restored-guard check and smoke evidence are recorded in the [integration receipt](../META/s940-integration/validation.json). The precise guard diagnosis and before/after checks are in [the maintenance record](../META/s940-integration/guard-generation-boundary.md). Publication is a later verification stage; these local records do not claim external bootstrap or hosted CI.

## In plain language

A route can cross the same tile more than once. That does not make the tile need to become active again: it is still one random mark. Counting distinct tiles prevents a false extra factor of small probability. We can now bound the cost of requiring a set of active tiles and separately count the simple routes through the lattice. The remaining bridge must show that this route calculation controls the actual correlations of gauge-field observables.

Analogy confidence: 95/100

The tiles are auxiliary activation marks attached to a continuous gauge field. They are not literal objects appearing independently in space.

## Carry-forward

Keep U4 and U5 open on the [M2 road](../docs/M2-PERCOLATION-COMPARISON.md): the conditional and combinatorial subunits have progressed, while their acceptance boundaries still require the actual connection and covariance comparison. Next construct the product of two copies of the joint law, prove its configuration-pair marginal, and identify the density after pushing the two marks forward to their union. Only that measure identity can justify using the symmetric union activity in a later local swap. If separate marks are retained, a swap must exchange marks together with links. A links-only swap fails the SU(2) identity/center-flip control.

The session follows the accepted M2 carry-forward from session 939. The area-law postmortem remains in force rather than receiving another exhausted tactical attempt. No existing sorry is discharged by these additive results, and no physics headline count is inferred from their helper declarations. Session 939's successful deployment and exact public readbacks are preserved in the new publication follow-up without rewriting its earlier local-validation account.
