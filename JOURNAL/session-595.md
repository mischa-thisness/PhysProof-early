# Session 595 — closability the elementary way, and the spectrum goes axiom-free

## Goal

Iteration 8. Step *into* the analytic core (the heartbeat-298 resolution): prove
**`diagOp.IsClosable` axiom-free**, by an elementary coordinate-convergence
argument on the diagonal graph — and refactor the s594 point-spectrum transport to
use it, lifting the Nelson dependency off `λₖ ∈ σₚ(D̄)`. This also builds the
sequential-closure / truncation-convergence machinery the eventual maximal-domain
(full-spectrum) construction needs.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+1 theorem, +reusable lemma, +refactor):

- **`diagOp_isClosable`** — *the diagonal operator is closable, axiom-free.* If
  `(0, y)` lies in the closure of the graph, sequential closure
  (`mem_closure_iff_seq_limit`, valid since `ℓ² × ℓ²` is metric hence
  Fréchet–Urysohn) gives graph points `(xₙ, D xₙ) → (0, y)`. Coordinate evaluation
  is `1`-Lipschitz on `ℓ²` (`lp.norm_apply_le_norm`), so at each `k`:
  `(D xₙ)ₖ = λₖ (xₙ)ₖ → λₖ·0 = 0` while `(D xₙ)ₖ → yₖ`; limit uniqueness gives
  `yₖ = 0`, hence `y = 0`.
- **The transport is now axiom-free.** `diagOp_closure_lam_mem_pointSpectrum` and
  `numberOperator_closure_n_mem_pointSpectrum` previously borrowed closability from
  `diagOp_isEssSelfAdjoint` (Nelson); they now use `diagOp_isClosable`. `#print
  axioms` confirms both dropped to `[propext, Classical.choice, Quot.sound]`.

## The honesty win (the point of the session)

The theorem `λₖ ∈ σₚ(D̄)` did not change — its *footprint* did. It went from
Nelson-dependent to axiom-free, not by weakening the claim but by proving its one
borrowed lemma (closability) directly. The lesson is sharp: **the Nelson toll was
never needed for the *spectrum*, only for *self-adjointness*.** The point spectrum
of the closure asks only that the closed graph be single-valued — closability —
and a symmetric diagonal operator is closable by elementary analysis. I had
imported a heavy axiom to get a light fact; replacing it made the result honest.
(The self-adjointness results `D̄ = D̄*` still, correctly, carry Nelson — that is
where the genuine analytic content lives.)

## What worked / what didn't

- **Worked:** the recon pinned every lemma — `mem_closure_iff_seq_limit`,
  `lp.norm_apply_le_norm`, `squeeze_zero`, `tendsto_nhds_unique` — before a line was
  written. The proof is the textbook argument transcribed.
- **Didn't (one fix):** `rw [tendsto_iff_norm_sub_tendsto_zero] at hfg` rewrote only
  the hypothesis, leaving the goal in `𝓝 (g j)` form so `squeeze_zero` (which needs
  `𝓝 0`) was stuck on a typeclass mismatch. `… at hfg ⊢` fixed it — rewrite both.

## Proof patterns discovered

- **Closability of a multiplication operator is a coordinate squeeze.** For a
  diagonal/multiplication operator, single-valuedness of the closed graph reduces,
  coordinate-by-coordinate, to: `(operator output)ₖ = (weight)ₖ · (input)ₖ`, and
  `input → 0` forces `output → 0`, contradicting `output → y` unless `yₖ = 0`. The
  `1`-Lipschitz coordinate eval (`lp.norm_apply_le_norm`) + `squeeze_zero` +
  `tendsto_nhds_unique` is the whole engine. Reusable for any `lp` multiplication
  operator — and the same truncation/coordinate machinery the maximal-domain
  characterization of `D̄` will run on.
- **Lighten the footprint before strengthening the theorem.** When a result borrows
  a heavy axiom for a light sublemma, prove the sublemma directly — the conclusion
  is unchanged, the `#print axioms` is honest, and the heavy axiom is reserved for
  the place that genuinely needs it.

## Difficulty calibration

Predicted: a moderate analytic build (~50 LOC, several Mathlib lemma lookups),
higher failure surface than recent clean iterations. Actual: matched — ~45 LOC, one
goal-vs-hypothesis `rw` fix. The recon made the analysis routine.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.1 —
  symmetric (indeed any densely-defined-with-closable-criterion) operators and the
  single-valued-closed-graph characterization of closability.
- Mathlib `mem_closure_iff_seq_limit` (sequential closure), `lp.norm_apply_le_norm`
  (coordinate bound) — the reused tools.

## In plain language
Picture a mixing board with countless independent channels, where channel k simply multiplies its input by its own fixed knob-setting. This session proves the board behaves sensibly in the limit: if you slide every input fader down toward silence, every output must fade to silence too, with no channel secretly leaving a leftover tone. You verify this one channel at a time, because each channel only scales by a fixed number, so an input fading to zero drags its own output to zero. The other win is honesty about tooling: an expensive blanket certificate had been vouching for this obvious fact, and it was dropped for a direct check, like realizing you don't need a structural engineer's sign-off to confirm a door swings shut flush when you can just push it and watch the gap close.
Analogy confidence: 80/100

## How this connects to the bigger picture

This is the first rung of the genuinely analytic part of the arc — not scaffolding
around the resolvent, but the kind of limit argument the resolvent build is made
of. `diagOp_isClosable` makes `D̄` exist *axiom-free* (its construction never needed
Nelson — only the *self-adjointness* of `D̄` does), and it hands forward the exact
machinery — sequential closure of the graph, coordinate convergence, the
`(output)ₖ = λₖ (input)ₖ` relation — that the maximal-domain characterization
`D̄.domain = {x : Σ λₖ²|xₖ|² < ∞}` will reuse. Half the full spectrum (`{λₖ} ⊆
σₚ(D̄)`) is now an axiom-clean theorem.

## What should happen next

- **`D̄`'s maximal domain** `{x : Σ λₖ²|xₖ|² < ∞}` and its explicit action
  `D̄ x = (λₖ xₖ)` — via the same sequential-closure argument (now warmed up), this
  time computing the *whole* closed graph, not just ruling out vertical pairs.
- **The bounded resolvent** `(D̄ − z)⁻¹ = diag(1/(λₖ − z))` for `z ∉ closure{λₖ}`,
  bounded by `1/dist(z, {λₖ})`, then `σ(D̄) = closure{λₖ}` — the full spectrum.

## Open questions

- The maximal-domain build needs the *forward* coordinate argument (a maximal-domain
  vector's truncations converge in the graph) in addition to this session's reverse
  one (graph limits are single-valued). Are they the same `squeeze_zero` skeleton
  with the roles of `0` and `y` swapped, or does the forward direction need a
  genuinely new summability estimate (`Σ λₖ²|xₖ|² < ∞ ⇒ truncations Cauchy`)? Likely
  the latter — that estimate is the real new content.

## Sorry status changes

None. 1 new sorry-free theorem (+ a reused-in-place helper); open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean`
  (+`diagOp_isClosable`; transport refactored to use it; +`Mathlib.Topology.Sequences`
  import)

## Session audit

- Full build: green (8568 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: `diagOp_isClosable` and the now-refactored transport both
  axiom-free (Nelson lifted off).

## Activity log highlights

recon the limit lemmas → diagOp_isClosable via sequential closure + coordinate
squeeze → refactor transport → λₖ∈σₚ(D̄) goes axiom-free → full build green.
