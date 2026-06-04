# Session 611 — Attacking the three open problems of the quantum cyclic universe

## Goal

Carry the s610 formalization of Carroll–Diachenko–Dulani (*Toward a Phenomenologically
Acceptable Quantum Cyclic Universe*, arXiv:2605.30405) one step further: directly **attack
the three items left open** — (1) why the spectrum should be commensurable, (2) the de Sitter
state→spacetime map, (3) the fine-tuned low-entropy initial condition — and supply *evidential
validation*, while preserving the irreducible cores as honestly open.

## What we advanced

Three new axiom-clean modules under `PhysProof/Physics/Cosmology/CyclicUniverse/` (36 new
declarations net; full build 0 errors / 6553 decls):

- **`CommensurabilityOrigin.lean`** — `commensurable_dense`: every finite spectrum is
  ε-approximable by a commensurable one (round `E_k/ε` to nearest integer; error `≤ ε/2` via
  `abs_sub_round`); `commensurable_approx_error`; `commensurable_imp_rational_ratios`;
  `commensurable_iff_hoSubset` (the "subset of a harmonic oscillator" framing).
- **`DeSitterConstraints.lean`** — the Gibbons–Hawking constraints any spacetime map must
  reproduce: `entropy_eq` (`S = π/GH²`), `entropy_eq_via_Lambda` (`S = 3π/GΛ`),
  `entropy_temperature_product` (`S·T = 1/2GH`), `dS_entropy_strictAnti` (entropy ↓ in Λ),
  `dimension_determined_by_Lambda` (`D = e^S` fixed by measured Λ, not free).
- **`FineTuning.lean`** — `past_hypothesis_is_entropy_minimum` (`S_QB = 0` is the global
  minimum = standard Past Hypothesis), `bbCount_strictMono`, `bb_safe_of_period_lt`,
  `bb_threshold_via_entropy` (Γ = e^{−S_BB} ⟹ threshold N_OO·e^{S_BB}).

Plus 3 evidential theorems in `CyclicUniverseTest.lean` instantiating each result on
representative/measured values, an independent simulation
(`scripts/sim-commensurability-density.py` → `fig5`), and companion-paper **v2** (new §4
"Attacking the open problems"), redeployed live.

## What worked / what didn't

- **Worked:** the rounding construction for `commensurable_dense` reduced to one Mathlib
  lemma (`abs_sub_round`) plus a clean `field_simp`/`linarith` error bound — first-try after
  the factoring lemma. The de Sitter identities all fell to `field_simp; ring` once `H, G ≠ 0`
  were in scope. `dS_entropy_strictAnti` used `div_lt_div_of_pos_left` directly.
- **Didn't (and shouldn't have):** I did **not** attempt to derive the state→spacetime map or
  a dynamical origin of commensurability — those are genuinely open. Resisting the pull to
  dress a partial result as a solution was the main discipline.
- **Caught a near-overclaim:** the density-demonstration agent found that a commensurable
  approximation tracks the true (incommensurable) evolution closely *only over a bounded
  horizon* — the relative phase `(E_k−E'_k)t` drifts over many periods. The figure caption and
  §4 prose were corrected to state the finite-horizon limitation explicitly.

## Formalization insights

- The honest "attack" pattern: when a problem is open, formalize the *surrounding structure*
  (necessary conditions, approximation density, boundary data) rather than the missing core.
  This converts "we have no idea" into "named open core + kernel-checked scaffold."
- `commensurable_dense` is a uniform-ω rounding bound; the deeper Dirichlet simultaneous-
  approximation theorem (common denominator `q`) is strictly stronger and is the natural next
  in-house target if a single-period statement is wanted.
- `field_simp` frequently *closes* equational goals outright; trailing `ring` then errors with
  "No goals" — drop it (recurred 4× this session; same trap as s610).
- The `@dashboard` prose lines trip `linter.style.longLine`; `set_option linter.style.longLine
  false` after imports is the sanctioned suppression (now on all 8 cyclic modules).

## Difficulty calibration

- Predicted medium for `CommensurabilityOrigin`; **actually medium** — the density proof was
  quick but the rational-ratio cast bookkeeping took a couple of iterations.
- Predicted medium for `DeSitterConstraints`; **actually easy-medium** — pure real-arithmetic
  identities, no surprises once `noncomputable` was applied to the `Real`-division defs.
- Predicted easy for `FineTuning`; **actually easy** — monotonicity + one threshold rewrite.

## Literature

- G. W. Gibbons & S. W. Hawking, "Cosmological event horizons, thermodynamics, and particle
  creation," *Phys. Rev. D* **15**, 2738 (1977) — de Sitter `S = A/4`, `T = H/2π`. The target
  thermodynamics of `DeSitterConstraints.lean`.
- T. Banks & W. Fischler, holographic finite-dimensional de Sitter Hilbert space (`D ~ e^{S_dS}`);
  see also "Holography, the Cosmological Constant and the Upper Limit of the Number of
  e-foldings" (arXiv:hep-th/0312014) — basis for `dimension_determined_by_Lambda`.
- Dirichlet's simultaneous approximation theorem (rationals dense; for reals α_i and `m ≥ 2`,
  integers `q, p_i` with `|qα_i − p_i| ≤ m^{−1/n}`) — the number-theoretic backdrop to
  `commensurable_dense`; our version is the simpler nearest-multiple bound.
- L. Dyson, M. Kleban, L. Susskind, "Disturbing Implications of a Cosmological Constant,"
  *JHEP* **0210**, 011 (2002) — the Boltzmann-Brain / finite-D recurrence backdrop for
  `FineTuning.lean`.
- Notably, a related work surfaced: "Conditional Cosmological Recurrence in Finite Hilbert
  Spaces" (inspirehep 9107785) — adjacent territory worth a future read.

## How this connects to the broader project

The de Sitter constraints reuse the same horizon-entropy `S = A/4` constant that the
`Foundations/Holography/BekensteinBousso` triangle witnesses; the cyclic-universe Hamiltonian
remains the `diagOnBasis` of the s588–609 spectral arc. The "named open core + kernel-checked
scaffold" pattern is the same honesty discipline as the AWARENESS `_unconditional` companions
and the In-Verse Elephant §8 permanent gaps.

## What should happen next

- (Optional) Formalize the full Dirichlet simultaneous-approximation version: a *single* `q`
  giving a *single* near-period for the whole spectrum (stronger than per-mode rounding).
- (Optional) An approximate-recurrence theorem: bound `‖ψ_E(t) − ψ_{E'}(t)‖ ≤ (Σ‖α_k‖)·ε·|t|`
  to make the "bounded-horizon tracking" of fig5 a Lean theorem (needs `‖e^{iθ}−1‖ ≤ |θ|`).
- Leave the three irreducible cores open; do **not** add `sorry`-companions for them (they are
  not project-intended placeholders — cf. `project_companion_refusal_boundary`).

## Open questions

- Is "commensurability is dense" a genuine *answer* to "why commensurable?", or only a
  dissolution (empirically the exact question may be vacuous at finite resolution)?
- Does a dynamical mechanism (a preferred ω from some deeper theory) exist, or is
  commensurability forever a boundary condition like the Past Hypothesis?

## Sorry status changes

None. All new declarations are sorry-free and axiom-clean (`propext, Classical.choice,
Quot.sound` only). Open-sorry count unchanged at 11.

## Files modified

- New: `PhysProof/Physics/Cosmology/CyclicUniverse/{CommensurabilityOrigin,DeSitterConstraints,FineTuning}.lean`
- New: `scripts/sim-commensurability-density.py`, `Papers/quantum-cyclic-universe/figures/fig5-density-approximation.svg`
- Modified: `PhysProof.lean` (+3 imports), `CyclicUniverseTest.lean` (+3 evidential theorems),
  the original 5 cyclic modules (`longLine` suppression), `Papers/quantum-cyclic-universe/index.html`
  (v2 §4 + fig5 + anchors), `dashboard/src/assets/cyclic-universe-paper.js` (rebundled),
  `heartbeats.md` (HB 307).

## Session audit

Full build green (0 errors / 6553 decls). `make conditional-form` / `axiom-discharge` /
`vacuous` flag none of the new declarations. `#print axioms` clean on all headline theorems.
9 cyclic nodes live; companion paper v2 + fig5 served and verified at
physproof.thisness.us/cyclic-universe (Puppeteer 10/0). Surgical commit (explicit pathspecs;
generated dotfiles left to the lifecycle).

## Activity log highlights

Authored 3 attack modules (each built ≤2 iterations) → wired + retrofitted longLine →
density-demonstration agent (max error 0.248 ≤ 0.25; recurrence residual 1.4 vs 7e-14) →
validation extension → paper v2 with honest bounded-horizon caveat → rebundle → sync + deploy
→ heartbeat 307.
