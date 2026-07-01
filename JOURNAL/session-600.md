# Session 600 — the spectrum's lower bound: `closure{λₖ} ⊆ σ(D_max)`

## Goal

Iteration 13 (session 600). The **easy half** of the full spectrum: prove
`closure{λₖ} ⊆ σ(D_max)` — the spectrum of the self-adjoint operator contains the
closure of its eigenvalue set. With the (deferred) bounded-resolvent upper bound
`σ(D_max) ⊆ closure{λₖ}`, this gives `σ(D_max) = closure{λₖ}`, the full spectrum.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+1, axiom-free):

- **`diagOpMax_closure_range_subset_spectrum`** — `closure{λₖ} ⊆ σ(D_max)`. Two
  facts and `closure_minimal`:
  - `σₚ(D_max) ⊆ σ(D_max)`: for the *closed* operator `D_max`
    (`diagOpMax_isClosed`, s596), `spectrum_eq_union` decomposes
    `σ = σₚ ∪ σc ∪ σr`, so the point spectrum is in the spectrum.
  - `σ(D_max)` is **closed**: it is the complement of the open resolvent set
    (`resolventSet_isOpen`, `isClosed_compl_iff`).
  - `σₚ(D_max) = {λₖ}` (s598), and a closed set containing `{λₖ}` contains
    `closure{λₖ}` (`closure_minimal`).

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` — axiom-free.

## What worked / what didn't

- **Worked:** the project's `Spectrum.lean` already had every piece —
  `spectrum_eq_union` (the point/continuous/residual decomposition for closed
  operators) and `resolventSet_isOpen`. The proof is three lines on top of them.
- **Didn't (two fixes, both name/elaboration):** (1) the recurring `closure`
  collision — inside the `UnboundedOperator` namespace, `closure` is the *operator*
  closure, so the topological set closure in the statement needed `_root_.closure`.
  (2) `spectrum_eq_union` takes its operator explicitly (a section `variable (T)`),
  and `spectrum` is a `def` (use `exact`/defeq for the closedness, not `rw`/`show`
  with a `ᶜ` that mis-parsed).

## Proof patterns discovered

- **The spectrum's lower bound is point-spectrum + closedness.** `σₚ ⊆ σ` (from the
  decomposition for closed operators) and `σ` closed (resolvent set open) together
  give `closure(σₚ) ⊆ σ` by `closure_minimal` — no resolvent, no analysis. The
  *upper* bound is where the resolvent does its work.

## Difficulty calibration

Predicted: clean, ~25 LOC. Actual: matched — the only friction was the
namespace-`closure` collision (now a known trap, third time this session) and the
explicit-`T` / `def`-vs-`rw` elaboration.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VII.3 — the
  spectrum is closed; the point spectrum is contained in it; for a multiplication
  operator the spectrum is the closure of the multiplier's range.

## In plain language
Picture the operator's spectrum as a plot of land whose fence is sealed all the way around, so it owns every point on its own boundary (that is the spectrum being a closed set). You already know a scatter of survey stakes standing inside the plot (the eigenvalues, all provably in the spectrum). Because the fence is sealed, wherever those stakes crowd toward a spot, that limiting spot must lie inside the plot too, so the entire filled-in cluster of stakes (their closure) is contained in the land. This session pins down only the 'the plot is at least this big' direction; showing the plot is exactly the filled-in stakes and nothing more is the harder remaining half.
Analogy confidence: 82/100

## How this connects to the bigger picture

The full spectrum `σ(D_max) = closure{λₖ}` has two inclusions. This session lands
the lower bound `⊇` (the spectrum is at least the eigenvalue closure), cleanly and
axiom-free, by assembling the project's existing closed-operator spectral
machinery. The upper bound `⊆` is the bounded resolvent `(D_max − z)⁻¹ =
diag(1/(λₖ − z))` for `z ∉ closure{λₖ}` — the one genuinely analytic rung left,
fully scoped (surjectivity clean via `λₖ xₖ = yₖ + z xₖ ∈ ℓ²`; the vehicle a
bounded multiplication operator on `ℓ²`). For the number operator, `closure ℕ = ℕ`
(closed in `ℂ`), so this already says `ℕ ⊆ σ(N_max)`.

## What should happen next

- **The bounded resolvent** → `σ(D_max) ⊆ closure{λₖ}`, completing `σ(D_max) =
  closure{λₖ}` and `σ(N_max) = ℕ`. A focused 1–2 iteration build: (i) the bounded
  multiplication operator `mulℓ²(c)` for bounded `c` (a `ContinuousLinearMap`, norm
  `≤ sup‖c‖`, via `lp.norm_mono`); (ii) instantiate at `c = 1/(λₖ − z)`
  (bound `1/infDist(z, closure{λₖ})`, positive by `infDist_pos_iff_notMem_closure`);
  (iii) verify it inverts `D_max − z` and package `z ∈ resolventSet`.

## Open questions

- The `resolventSet` membership in `Spectrum.lean` is stated as `Bijective
  (shiftByScalar z) ∧ ∃ R bounded, (inverse-witness)`. Building the witness `R` and
  the bijectivity is the bulk of the resolvent iteration — is the cleanest order to
  build `R` first (the bounded multiplication operator) and derive bijectivity from
  `R ∘ (D−z) = id = (D−z) ∘ R`, or to prove bijectivity directly and invoke the
  bounded-inverse theorem? The former reuses the `mulℓ²` infrastructure most.

## Sorry status changes

None. 1 new sorry-free theorem; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+1)
- `heartbeats.md` (heartbeat 299)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guard on the new theorem.
- `#print axioms`: axiom-free.

## Activity log highlights

σₚ ⊆ σ via spectrum_eq_union (D_max closed) + σ closed (resolventSet open) +
closure_minimal → closure{λₖ} ⊆ σ(D_max), axiom-free → full build green.
