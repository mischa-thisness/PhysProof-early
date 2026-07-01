# Session 598 — the exact point spectrum of the self-adjoint operator: `σₚ(D_max) = {λₖ}`

## Goal

Iteration 11. With `D̄ = D_max` settled (s597), pin the **point spectrum of the
genuine self-adjoint operator**: `σₚ(D_max) = {λₖ}` exactly. This is the
point-spectrum half of the full spectrum `σ(D̄) = closure{λₖ}`, now stated on the
actual self-adjoint operator rather than the core. The remaining continuous part
(the resolvent) is a separate multi-iteration build.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+3, all axiom-free):

- **`diagOpMax_lam_mem_pointSpectrum`** — each `λₖ ∈ σₚ(D_max)`, *for free*: rewrite
  `D_max = D̄` (s597) and invoke the s594 transport `λₖ ∈ σₚ(D̄)`.
- **`diagOpMax_pointSpectrum_subset_range`** — `σₚ(D_max) ⊆ {λₖ}`: **no new
  eigenvalues on the maximal domain.** A nonzero eigenvector has some `xₖ ≠ 0`, and
  the diagonal kernel condition `(λₖ − z) xₖ = 0` at that coordinate forces
  `z = λₖ` — the same coordinate argument as the core (s588), now run on the
  maximal domain.
- **`diagOpMax_pointSpectrum`** — **`σₚ(D_max) = {λₖ}`** by antisymmetry.

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` — axiom-free. (The
forward leans on the s595 axiom-free transport; the reverse is elementary.)

## What worked / what didn't

- **Worked:** the forward inclusion was *free* — `D̄ = D_max` (s597) turns "λₖ is an
  eigenvalue of the closure" (s594) directly into "λₖ is an eigenvalue of D_max".
  The reverse is a line-for-line transcription of s588's core argument, since the
  coordinate kernel argument never used the domain being finite-support.
- **Didn't (one fix):** a forward-reference — the new section invoked
  `diagOp_closure_lam_mem_pointSpectrum`, which lives in a *later* section of the
  file. Moved the new section below the transport (Lean is order-sensitive).

## Proof patterns discovered

- **The eigenvalues don't grow under closure (for a diagonal operator).** Point
  spectrum can only *grow* under extension in general (s594), but for a diagonal
  operator the reverse holds too: the coordinate kernel argument bounds the
  eigenvalue set by `{λₖ}` on *any* invariant domain, core or maximal. So passing
  `core → closure` leaves `σₚ` exactly `{λₖ}`. The forward is free from the closure
  identity; the reverse is domain-agnostic.

## Difficulty calibration

Predicted: clean consolidation, ~50 LOC, mostly mirroring s588. Actual: matched —
the only friction was a section-ordering forward reference.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VII–VIII —
  the point spectrum of a multiplication operator is the (closure of the) range of
  the multiplier's essential values; here the discrete eigenvalue set `{λₖ}`.

## In plain language
Picture a mixing board where every channel has its own fixed volume knob: channel k always multiplies its signal by the preset factor λₖ, and the channels never bleed into one another. The board's 'characteristic' scaling factors — the ones for which some pure single-channel signal comes out merely rescaled — are exactly the numbers printed on the knobs, {λₖ}, and nothing else: no mix of channels ever conjures a new one. This session proved that this list stays exactly the same whether you use only the handful of channels you can hold down at once (the small 'core' board) or the full infinite board (the 'maximal' one) — widening the board never adds a new characteristic factor.
Analogy confidence: 80/100

## How this connects to the bigger picture

The full spectrum `σ(D̄) = closure{λₖ}` decomposes as point + continuous. This
session nails the **point** part on the genuine self-adjoint operator:
`σₚ(D_max) = {λₖ}`, axiom-free. With `D_max` self-adjoint (s597) and its point
spectrum exactly `{λₖ}`, the only thing between here and the full spectrum is the
**resolvent**: for `z ∉ closure{λₖ}`, `(D_max − z)⁻¹ = diag(1/(λₖ − z))` is bounded
(by `1/dist(z, closure{λₖ})`, positive since `z` is outside a closed set —
`infDist_pos_iff_notMem_closure`), giving `z ∈ ρ(D_max)`, hence
`σ(D_max) ⊆ closure{λₖ}`. That, with this session's point spectrum, closes it.

## What should happen next

- **The bounded resolvent** → `σ(D_max) = closure{λₖ}` (the full spectrum). The one
  new estimate is the inf-distance positivity `0 < dist(z, closure{λₖ})` for `z`
  outside, then the coordinatewise `|1/(λₖ − z)| ≤ 1/dist` + `lp.norm_mono` bound —
  the same lever as the s584 orbit bound. A focused multi-iteration build.
- The number-operator specialization (`σₚ(N_max) = ℕ`, ground state, gap) is now a
  one-liner from `diagOpMax_pointSpectrum` at `λ n = n` (deferred trivially).

## Open questions

- For the resolvent, is `(D_max − z)` surjective onto `ℓ²` the cleanest path
  (solve `xₖ = yₖ/(λₖ − z)`, check `x ∈ maxDomain`), or is it better to build the
  bounded inverse `R z` first and verify `R z ∘ (D_max − z) = id` / `(D_max − z) ∘
  R z = id`? The latter matches the project's `resolventSet` shape (a bounded `R`
  with the inverse property) more directly.

## Sorry status changes

None. 3 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+3)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: `σₚ(D_max) = {λₖ}` axiom-free.

## Activity log highlights

forward free via D̄ = D_max + s594 → reverse mirrors s588 on the maximal domain →
σₚ(D_max) = {λₖ} by antisymmetry, axiom-free → full build green.
