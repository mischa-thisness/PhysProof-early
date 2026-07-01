# Session 610 — The Clock That Strikes Once: formalizing the quantum cyclic universe

## Goal

Ingest a freshly-uploaded paper — Carroll, Diachenko & Dulani, *Toward a Phenomenologically
Acceptable Quantum Cyclic Universe* (arXiv:2605.30405v1, May 2026) — into PhysProof
end-to-end: formalize its rigorous core in Lean (honestly, no faked closures), surface the new
theorems as inspectable nodes in the dashboard graph, ground its inputs in real measurements,
and publish a creative companion paper that uses the project to support-and-challenge the
original. Balanced/honest stance; full live deploy.

## What we proved

Six new modules under `PhysProof/Physics/Cosmology/CyclicUniverse/` (+ a Validation file), all
sorry-free and axiom-clean (`propext, Classical.choice, Quot.sound` only); full build 0 errors
/ 6517 declarations:

- `psi_periodic` — **commensurable spectrum ⟹ exact periodicity** (`psi α E (t+T_*) = psi α E t`,
  `T_* = 2π/ω`), via `Complex.exp_int_mul_two_pi_mul_I`. The mathematical heart of the paper.
- `no_period_of_irrational` / `period_forces_rational_ratio` — **the converse necessity**: exact
  periodicity forces rational energy ratios among populated modes; a single irrational ratio
  forbids any period.
- `pa_sum` — **Born normalisation** `∑_a p_a = ‖α‖²` from the completeness relation `∑_a Π_a = 1`.
- `SQB_periodic` — **the entropy excursion recurs exactly** each period (the paper's Fig. 1),
  for general non-energy-aligned macrostates.
- `SQB_even` — **bounce time-symmetry** in the real gauge; `SQB_zero_of_minimal` — the Quantum
  Past Hypothesis (`S_QB = 0`).
- `bb_window_nonempty` (`10^10 < e^{10^66}`) and the capstone
  `quantum_cyclic_universe_periodic_and_BB_safe` — commensurability ⟹ exact periodicity ∧ exact
  entropy recurrence ∧ positive finite period ∧ non-empty Boltzmann-Brain-avoidance window.

(Concurrently, two loop-tagged s610 fixes also landed: doc-hygiene clearing 9 doc-staleness
false positives, and a Spin(10) GUT honesty fix replacing a vacuous anomaly conjunct.)

## What we advanced but didn't complete

The conjectural/open items were deliberately *not* formalized (and must not be faked): the de
Sitter state→spacetime map (paper §V) and the origin of commensurability ("we have no idea").
These were carried into s611 as a dedicated attack. The continuum-symbol L²(μ) operator
(interval-spectrum mass-gap continuum) remains the natural next operator-theory step.

## What worked / what didn't

- **Worked:** the paper's Hamiltonian is literally the project's `diagOnBasis`, so the whole
  arc slotted onto existing scaffolding — each module built in ≤2 iterations. `psi_periodic`
  fell to one Mathlib lemma. The headline `SQB_periodic` was nearly free once we saw `p_a` is a
  function of `psi(t)`, so excursion-periodicity inherits from state-periodicity.
- **Didn't (by design):** no attempt at the §V spacetime map. Rendering its metric ansatz as a
  theorem would have manufactured a derivation that does not exist.

## Proof patterns discovered

- **Function-of-the-state inheritance:** any quantity defined as `F(psi α E t)` inherits exact
  periodicity from `psi_periodic` for free — no need to re-prove through the bilinear form.
- **Completeness collapse:** `∑_a ⟨v|Π_a|v⟩ = ⟨v|v⟩` reduces to `Finset.sum_comm` twice +
  `Matrix.sum_apply` + `C.complete` + `Matrix.one_apply_*` (Born-normalisation pattern, reusable
  for any PVM-style coarse-graining).
- **`@dashboard` is a nested Lean comment:** the header block must terminate with `---` (not
  `-/`) when an `@experiment` block follows, so the whole thing is one nested `/- … -/`.

## Formalization insights

- `Complex.norm_exp_ofReal_mul_I` (= 1) is the clean tool for the static-population lemma; write
  the phase as `exp(↑θ * I)` to expose it.
- `Complex.normSq_eq_norm_sq` bridges `normSq` ↔ `‖·‖²` (the abs/norm naming churn otherwise
  bites in `pa_sum`).
- The bespoke companion paper is served by the Worker: bundle `Papers/<slug>/index.html` +
  figures into `dashboard/src/assets/<slug>-paper.js` and add a `/slug` route in
  `dashboard/src/index.js` (modelled on `bundle-awareness-paper.js`).

## Difficulty calibration

- `psi_periodic`: rated medium, actually easy — `Complex.exp_int_mul_two_pi_mul_I` collapses the
  per-period factor to 1 in one rewrite.
- `no_period_of_irrational`: rated hard, actually medium — `Complex.exp_eq_one_iff` gives the
  winding integers; reconstructing the rational ratio is a cross-multiplication.
- `pa_sum`: rated medium, actually medium — the completeness triple-sum collapse needed careful
  `Finset.sum_comm` ordering and `Matrix.sum_apply`.

## Literature

- S. M. Carroll, N. Diachenko, S. Dulani, *Toward a Phenomenologically Acceptable Quantum
  Cyclic Universe*, arXiv:2605.30405v1 [gr-qc] (2026) — the formalized source.
- S. M. Carroll, *Reality as a Vector in Hilbert Space*, arXiv:2103.09780 (2021) — the
  state-vector-realist setting.
- L. Dyson, M. Kleban, L. Susskind, *Disturbing Implications of a Cosmological Constant*, JHEP
  **0210**, 011 (2002) — the finite-D recurrence / Boltzmann-Brain backdrop.
- G. W. Gibbons & S. W. Hawking, *Phys. Rev. D* **15**, 2738 (1977) — de Sitter `S = A/4`,
  `T = H/2π`; C. A. Egan & C. H. Lineweaver, *ApJ* **710**, 1825 (2010) — observable-universe
  entropy; Planck Collaboration, *A&A* **641**, A6 (2020) — Λ / H₀. (Validation inputs.)

## In plain language
Picture a rack of spinning clock hands, each turning at a different speed. If every hand's turning time is a whole-number multiple of one shared beat, the whole assembly clicks back to its exact starting arrangement after a single finite grand cycle — and any pattern you trace from the hands' positions (here, the universe's entropy curve) redraws itself identically each time around. The session proves this both ways: shared-beat hands guarantee an exact repeat, but if even one hand's speed is an irrational fraction of the others, the arrangement never lands back exactly, so no repeat can exist. It also checks the bookkeeping — the fractions of time spent in each configuration add up to a full whole — and that there is a comfortable stretch of the cycle before any freak coincidence could recur.
Analogy confidence: 84/100

## How this connects to the mass gap

The cyclic-universe Hamiltonian `Ĥ|k⟩ = E_k|k⟩` is the bounded diagonal operator `diagOnBasis`
built across s588–609 for the Yang–Mills mass-gap road (spectrum = closure of the essential
range; the `{0} ∪ [Δ,∞)` gap shape). A commensurable spectrum is a sub-lattice of that
operator's integer (harmonic-oscillator) spectrum, so the periodicity and entropy results sit
directly on the mass-gap operator stack. The companion paper's "proved / measured / conjectural"
honesty map is the same discipline the mass-gap program uses to separate kernel-checked theorems
from physics assumptions.

## What should happen next

- Attack the three open items (origin of commensurability, de Sitter map, fine-tuned IC) with
  honest partial results + evidential validation. (Done in s611.)
- Consider the continuum-symbol L²(μ) operator for an interval-spectrum mass-gap continuum.

## Open questions

- Is the commensurability requirement explicable from deeper dynamics, or is it a boundary
  condition like the Past Hypothesis?
- Which Hilbert-space factorisation (quantum mereology) makes the non-energy-aligned macrostates
  — where all the entropy dynamics live — the physical ones?

## Sorry status changes

None. All new declarations sorry-free and axiom-clean. Open-sorry count unchanged at 11.

## Files modified

- New: `PhysProof/Physics/Cosmology/CyclicUniverse/{Spectrum,Periodicity,BoltzmannEntropy,TimeSymmetry,BoltzmannBrainBound}.lean`,
  `PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean`.
- New: `Papers/quantum-cyclic-universe/` (index.html + 4 SVG figures), `scripts/sim-cyclic-universe.py`,
  `scripts/bundle-cyclic-universe-paper.js`, `dashboard/src/assets/cyclic-universe-paper.js`.
- Modified: `PhysProof.lean` (+6 imports), `dashboard/src/index.js` (route + nav/palette),
  `docs/pillar-criteria.json`, `Papers/README.md`.

## Session audit

Full build green (0 errors / 6517 decls). `#print axioms` clean on all headline theorems;
honesty detectors (`conditional-form` / `axiom-discharge` / `vacuous`) flag none of the new
declarations. 6 cyclic nodes registered and live; companion paper *The Clock That Strikes Once*
served at physproof.thisness.us/cyclic-universe (Puppeteer 10/0). Independent simulation
reproduced the paper's Fig. 1 (time-average S_QB 4.30 vs paper's 4.316; Born-sum error 1e-15).
Surgical commit (explicit pathspecs; generated dotfiles left to the lifecycle).

## Activity log highlights

Read paper (23pp) → mapped infra via 3 Explore agents → authored 5 core modules sequentially
(each ≤2 build iterations) → Validation file → @dashboard wiring + full build → Workflow (5
parallel agents) for sim + 4 figures + registration → bespoke HTML paper authored by hand →
bundle + route + deploy + verify → header link → heartbeat 306 → surgical commit + push.
