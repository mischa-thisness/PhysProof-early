---
name: project_cyclic_universe_arc
description: s610 — formalized Carroll-Diachenko-Dulani 2026 quantum cyclic universe (arXiv:2605.30405) as PhysProof/Physics/Cosmology/CyclicUniverse/ + companion paper live at /cyclic-universe
metadata: 
  node_type: memory
  type: project
  originSessionId: fa0e451b-bb39-42b3-a4e4-172374bdef19
---

**s610** — Ingested & formalized *"Toward a Phenomenologically Acceptable Quantum
Cyclic Universe"* (Carroll, Diachenko, Dulani, arXiv:2605.30405v1, 2026). New subtree
`PhysProof/Physics/Cosmology/CyclicUniverse/` — 5 modules, all sorry-free & axiom-clean
(only propext/Classical.choice/Quot.sound):

- `Spectrum.lean` (`cyclic_universe_spectrum`) — `psi α E t` evolved state, `Commensurable`
  predicate, `period ω = 2π/ω`, `norm_psi` (energy-basis populations are STATIC ⇒ entropy
  dynamics need non-energy-aligned macrostates).
- `Periodicity.lean` (`cyclic_universe_periodicity`) — THE centerpiece. `psi_periodic`
  (commensurable ⇒ exact period, via `Complex.exp_int_mul_two_pi_mul_I`) AND the converse
  `no_period_of_irrational` / `period_forces_rational_ratio` (necessity, via
  `Complex.exp_eq_one_iff` + Irrational). Both halves of the dichotomy.
- `BoltzmannEntropy.lean` (`cyclic_universe_entropy`) — `Coarsegraining` struct (Hermitian
  projector matrices + completeness), `qform`/`pa`/`SQB`, `pa_sum` (Born normalisation via
  completeness triple-sum collapse), `SQB_periodic` (excursion recurs exactly — FREE once you
  see `pa` is a function of `psi(t)`), `SQB_nonneg`, `SQB_zero_of_minimal` (Quantum Past Hyp).
- `TimeSymmetry.lean` (`cyclic_universe_time_symmetry`) — `SQB_even` (bounce symmetry,
  real-gauge sufficiency of paper eq. 25; general necessity left as documented physics).
- `BoltzmannBrainBound.lean` (`cyclic_universe_bb_bound`) — `bb_window_nonempty`
  (10^10 < e^(10^66) via `Real.add_one_lt_exp`), capstone
  `quantum_cyclic_universe_periodic_and_BB_safe` (genuinely derived, NOT conditional-form).
- Validation: `PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean`
  (`cyclic_universe_test`) — de Sitter entropy/temperature + observable-universe entropy
  measurements (log10-encoded, Planck/Gibbons-Hawking/Egan-Lineweaver DOIs), order hierarchy
  S_dS≫S_universe, links to `bb_window_nonempty`.

**Key insight**: the paper's Hamiltonian Ĥ|k⟩=E_k|k⟩ IS the project's `diagOnBasis`
(s588-609 [[project_diagonal_spectral_arc]]) — slotted onto existing scaffolding.

**Deliverables live**: companion paper *"The Clock That Strikes Once"* at
`Papers/quantum-cyclic-universe/index.html` → served at **physproof.thisness.us/cyclic-universe**
(route added in `dashboard/src/index.js`, bundled via `scripts/bundle-cyclic-universe-paper.js`
→ `dashboard/src/assets/cyclic-universe-paper.js`, modelled on bundle-awareness-paper.js).
4 SVG figures (cream house style) + `scripts/sim-cyclic-universe.py` (independent Fig-1
reproduction: time-avg S_QB 4.30 vs paper 4.316, Born-sum error 1e-15). Registered in
`docs/pillar-criteria.json` + `Papers/README.md`. 6 nodes in the live graph.

**s611 — attacked the 3 open problems (paper v2 §4), honest partial progress, all axiom-clean:**
- `CommensurabilityOrigin.lean` (`cyclic_universe_commensurability_origin`) — **`commensurable_dense`**:
  any finite spectrum is ε-approximable by a commensurable one (round E_k/ε to nearest int,
  error ≤ ε/2 via `abs_sub_round`). So commensurability fine-tuning = artifact of EXACT equality.
  Plus `commensurable_imp_rational_ratios`, `commensurable_iff_hoSubset`.
- `DeSitterConstraints.lean` (`cyclic_universe_desitter_constraints`) — can't derive the
  state→spacetime map (still open); formalized the Gibbons-Hawking constraints it MUST satisfy:
  S=A/4=π/GH²=3π/GΛ, T=H/2π, S·T=1/2GH, `dS_entropy_strictAnti` (smaller Λ → bigger S → bigger D),
  `dimension_determined_by_Lambda` (D=e^S fixed by measured Λ, not free).
- `FineTuning.lean` (`cyclic_universe_fine_tuning`) — `past_hypothesis_is_entropy_minimum`
  (S_QB=0 IS the global min = standard Past Hypothesis, not extra); `bbCount_strictMono`,
  `bb_safe_of_period_lt`, `bb_threshold_via_entropy` (Γ=e^{-S}→ threshold N_OO·e^S).
- Evidential: `scripts/sim-commensurability-density.py` → `fig5-density-approximation.svg`
  (max|E-E'|=0.248≤0.25; recurrence residual generic 1.4 vs commensurable 7e-14; tracking close
  ONLY over bounded horizon — phases drift over many periods, caption says so). 3 evidential
  theorems in CyclicUniverseTest. **HONESTY KEY**: none of the 3 cores SOLVED — reframed from
  "we have no idea" to "named irreducible core + kernel-checked surrounding structure".
- 9 cyclic nodes live; paper v2 live; full build 0 errors/6553 decls. longLine option added to all
  8 cyclic modules (suppresses the @dashboard-prose style warning).

**Honesty stance** (balanced): kernel-checked the periodicity/entropy core, measured the
de Sitter inputs, and preserved the conjectural §V spacetime map + the unexplained origin of
commensurability as OPEN (never rendered as theorems). See [[feedback_journal_standard]].

## Former index line (preserved verbatim at the s646 trim)

- [project_cyclic_universe_arc.md](project_cyclic_universe_arc.md) — **s610** — formalized Carroll-Diachenko-Dulani quantum cyclic universe (arXiv:2605.30405) as PhysProof/Physics/Cosmology/CyclicUniverse/ (5 modules + validation, axiom-clean) + companion paper "The Clock That Strikes Once" LIVE at /cyclic-universe; the paper's Hamiltonian = diagOnBasis
