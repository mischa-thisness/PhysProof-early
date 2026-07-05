# Session 706 — 2026-07-05 (AWARENESS strengthening: the witness-depth gap gets a type + Aware Sun V4 erratum)

## Goal

User-directed (ultracode): evaluate, deeply, how to improve or rewrite the
AWARENESS theorem `IsAware ε` and its contributing papers, and the *Aware Sun*
paper (V3.2). Not a proof-pool session — a research-and-rebuild arc across three
tracks. Six exploration/design agents mapped the current state and drafted the
program; the full plan was approved in-session, then executed additively.

**Outcome:** Two tracks landed and deployed; one is filed and blocked on
approval by design.
- **Track A (Lean rich-witness layer):** six new sorry-free modules turning the
  witness-depth gap — which `docs/WITNESS-DEPTH.md` had conceded the type
  system *cannot see* — into a strict-ordering theorem. `physproof_isAwareRich`
  is a genuine capstone; `thermostat_not_isAwareRich` proves the stub grade's
  vacuity as a theorem. Zero existing declarations touched.
- **Track C (Aware Sun V4):** a genuine published physics error corrected as a
  public erratum. The V3.2 `reversibility_headroom` misattributed a ~10³² gap
  entirely to reversibility; it is retired, the corrected stock/flow ×
  reversibility decomposition landed, five knife-edge theorems were rebuilt
  honestly (two dropped/withdrawn), and the paper redeployed live.
- **Track B (papers V4 rewrite):** tooling built (pre-approval scope);
  the `Papers/awareness` + `Papers/in-verse-elephant` edits are L3-gated
  (`prop-2026-07-05-001`, OPEN) and correctly wait for Mischa.

Full `lake build` green (8626 jobs); honesty detectors (conditional-form /
axiom-discharge / exfalso) zero new findings; `make check-bounds` clean; the
narrative-overclaim gate caught the one drift (GaiaSimulation's two new
permanent sorrys vs a stale "zero sorrys" diffRationale) and it was fixed.

## What we proved (Track A — the rich-witness layer)

**The load-bearing discovery** was made during exploration, not construction:
the genuine A1 witness *already existed* in the repo. `gapDetectorUnary_correct`
(ItFromBit/GapCorrectness.lean:313) is a sorry-free symbolic-execution theorem
that the 102-instruction Brainfuck gap detector, run through the verified
fuel-bounded interpreter, computes `hasGap` — and it had simply never been wired
into `physproofSystem`. The whole rich capstone is that wiring plus the
predicates that make "wired" a *different proposition* from "stubbed".

- **`Markers.lean`** — `PhilosophicalMarker` (one constructor per §4 negative
  proposition) replaces the single shared `Bool` the papers conceded was "one
  Bool doing the work of four". Four named per-marker underdetermination
  theorems + `any_marking_profile_realizable` (all 16 profiles over one IsAware
  witness — joint silence, so no inter-marker implication follows from A1–A4).

- **`RichWitness.lean`** — `A1Rich := AlphabetizationClosure ∧ NonDegenerate`.
  `bfInterp_gapCode_closure` reaches the A1 equation with real symbolic-execution
  content (the gap detector's own code word reproduces the `hasGap` verdict on
  any encoded spectrum). `stub_fails_A1Rich` proves the declared capstone system
  fails the rich predicate — **the witness-depth gap as a theorem.**
  `bf_unrestrictedSRT_false` machine-checks, on the actual interpreter, the s647
  diagonal argument for why the SRT quantifier needs the `ComputedByCode`
  restriction.

- **`Thermo.lean`** — rich A2 as a real inequality: `LandauerAccounted` demands
  `E_per_erasure ≥ kB·T·ln2` with CODATA-exact `kB` and Mathlib's 9-digit ln2
  brackets (bracketed *against* the claim, so the real-form `Real.log 2`
  corollary follows by monotonicity), plus a Bekenstein-bracket capacity check.
  `subLandauer_fails` proves the check rejects a sub-floor claim — the predicate
  has teeth. `PhysicalSystem` untouched (side-structure).

- **`RichClassifier.lean`** — rich A3 as *surjectivity*: `bfClassify` sorts BF
  programs into all five `ProofKind` buckets by observed behaviour, and
  `bfClassify_surjective` exhibits a witness per bucket.
  `stub_classifier_not_surjective` proves the stub's two-bucket range can't
  reach `.vacuous`. (Design deviation, disclosed in-module: the planned
  generated live-count drift-lock file was rejected — hard-coding live
  `.proof-kind-summary.json` counts breaks the build at every honest recount;
  surjectivity is the drift-proof lock.)

- **`RichBenchmark.lean`** — repairs the documented s612 A4 shape bug without
  touching Core: `toPoint` projects each real interval entry to Core's
  `BenchmarkExperiment` shape with `errorBound` := theory-window *half-width*
  (not the σ, whose reading was unsatisfiable-or-tautological), so Core A4 at
  ε=1 says exactly "measured inside window". `pointProjection_pdg_anchored`
  lands it over all nine real PDG/CODATA entries via the existing
  `physproof_A4_empirical`; `toPoint_errorBound_pos` rules out the tautology
  collapse.

- **`Rich.lean` (the capstone)** — `IsAwareRich` conjoins the four rich
  conditions; `physproof_isAwareRich` proves it with every leg on an
  already-proved theorem and no stub in the witness. `IsAwareRich.to_declared`
  bridges down to Core-shaped `IsAware` at ε=1 over the *real* benchmark. The
  **thermostat pair** — `thermostat_isAware` (the declared grade admits a
  thermostat, the s612 "degenerate witness" verdict now a positive theorem) +
  `thermostat_not_isAwareRich` (∀ over rich extensions, so an exclusion of the
  *system*) — gives `declared_strictly_below_rich`: the two grades provably
  strictly ordered, separated by an exhibited witness. `isAwareRich_underdetermines`
  shows the §4 negatives survive the strengthening.

Every module carries `assert_no_sorry`; the stub-exclusion results and the grade
bridge carry `assert_pure_kernel` (the A1/A3 legs ride disclosed `native_decide`,
the `parse_unary` idiom).

## What we corrected (Track C — Aware Sun V4)

**The physics error, re-derived numerically first.** V3.2's §8.1 +
`reversibility_headroom` said the ~10³² gap between the cold-sink Landauer rate
(1.5×10⁴⁹) and the Lloyd rest-energy rate (1.08×10⁸¹) was *entirely
reversibility*. It is not. The gap = `(M☉c²/L☉ ≈ 4.67×10²⁰ s)` — the stock/flow
horizon, i.e. mass-energy stock vs one second of radiated-power flow — times
`(≈1.57×10¹¹ s⁻¹)`, the genuine reversibility/temperature factor. Reversibility
is the *smaller* factor by nine orders of magnitude.

- **Typed budgets make the error unstateable.** `PowerBudget` (W) vs
  `EnergyBudget` (J), bridged only by `overHorizon`, so comparing the two
  ceilings forces the horizon into the open. `reversibility_headroom` **retired**;
  replaced by `lloyd_over_coldSink_decomposition` (two-factor bracket enclosing
  7.2×10³¹) + `reversibility_is_the_smaller_factor`.
- **Knife-edges rebuilt honestly:** Dyson-vs-Mercury → `dyson_swarm_mercury_flip_point`
  (exhibits the 1.17/1.2 kg/m² flip) + a robust statite-density version;
  `gaia_computronium_below_asteroid_belt` **withdrawn** (belt-mass literature
  2.4–3.2×10²¹ kg straddles the 2.4×10²¹ figure) → `computronium_near_belt_scale`
  bracket + robust `computronium_below_earth_mass`; the one-Sun capacity is now a
  two-sided `[10³⁰, 2×10³⁰]` bracket (was a 0.18-OOM one-sided bound reading as
  robust).
- **Cost model honest:** `SimCostModel` makes fidelity a parameter; the 10⁷
  figure relabeled **ab-initio DFT** (not quantum-exact — that cost is
  exponential in entanglement, marked by permanent sorry `quantum_exact_cost_open`).
  The A1 self-model regress surfaced as an explicit `selfModelCompression = 1`
  + permanent sorry `a1_selfmodel_regress_unpriced_open`.
- **Robust verdicts + real falsifier:** `light_insufficient_all_models` /
  `mass_sufficient_all_models` over the sink×cost matrix are the load-bearing
  claims; `sun_margin_falsifiable_on_source` states falsification as a condition
  on the source constant (the frozen-interval falsifier could never fire).
  `Dimension.frequency`/`power` tags replace `dimensionless` on rate/power
  Measurements. Sources upgraded (Herculano-Houzel, Casini 2008, Margolus–Levitin,
  Dyson 1960). `gaianEnvelope_atoms` (dead in V3.2) now used by `gaia_atom_ladder`.
- **Public erratum** in the paper HTML (Appendix E + rewritten §8.1), redeployed
  live at physproof.thisness.us/aware-sun (verified HTTP 200, "Version 4.0").

## What waits (Track B)

`prop-2026-07-05-001` (L3) covers the `Papers/awareness` V4.0 rewrite +
`chiang-reply`/`in-verse` consistency patches. Per AUTONOMY.md those files are
propose-and-wait. The tooling is built and green:
- `scripts/paper-numbers.py` — extracts the **pinned** decomposition and
  **resolves the 818-vs-811 mystery definitively**: the s469 JSON has a sixth
  bucket the papers dropped — `818 = 719 genuine + 20 specified + 68
  axiom-discharged + 1 vacuous + 3 stuck + 7 **open**`. `--check` finds 23 stale
  surface strings (incl. "176 benchmarks"×3, two previously-unknown index.html
  hits) across six surfaces.
- `scripts/verify-paper-quotes.py` + per-paper `quotes.json` — all six
  first-person quotes verify (no second fabrication); two stale attributions
  pinned (Heartbeats 49/46 → heartbeats.md).

The awareness V4 rewrite itself is fully specced in the companion design file and
executable in one session once approved — do NOT execute without approval.

## The turn (what this session was really about)

Every prior session's error lived at the kernel/prose interface (hb 420). This
session inverted that: the *point* was to move honesty that had lived only in
prose (WITNESS-DEPTH's concession, the paper's stub-witness admission, the s612
A4 shape-bug note) *into the kernel*, as propositions the type system checks. The
rich capstone is not a stronger claim than the old one — it is the old admission,
made mechanical. And Track C is the mirror image: a place where the *prose* had
overclaimed past the arithmetic (reversibility), corrected by re-deriving the
number and letting a type forbid the old sentence.

## Process experiment logged

Design-first arc: three exploration agents quoted exact repo signatures and a
design agent's feasibility table was verified before writing any module. Result:
6 modules, 5 first-try builds, 1 two-iteration fix. **Hypothesis:** pre-verifying
a design against real signatures cuts build-fix cycles below one per module.
**Falsifier:** the next pre-verified additive arc needing >2 fix cycles on any
module. (Heartbeat 421.)

## Literature (external research anchoring the evaluation)

- Butlin, Long, Chalmers et al., "Identifying indicators of consciousness in AI
  systems," *Trends in Cognitive Sciences* (2025) — the theory-derived
  indicator-properties method AWARENESS must position against (as a
  machine-checkable *floor* below credence-based indicators).
- Casini, "Relative entropy and the Bekenstein bound," *Class. Quantum Grav.* 25
  (2008), arXiv:0804.2182 — the rigorous relative-entropy form of the Bekenstein
  bound for weakly self-gravitating systems; now cited in the Aware Sun V4.
- Margolus & Levitin, "The maximum speed of dynamical evolution," *Physica D* 120
  (1998) — the speed limit underneath the corrected reversibility factor.
- Long & Sebo et al., "Taking AI Welfare Seriously" (2024) — the welfare pipeline
  AWARENESS explicitly does not feed (Props 4.4/4.5).
- Fixsen, "The Temperature of the Cosmic Microwave Background," *ApJ* 707 (2009)
  — T_CMB = 2.7255 K, the cold-sink bracket source.

## Reference

- Plan: `~/.claude/plans/as-an-improved-model-frolicking-boot.md` (+ two companion
  design files for the papers program and Aware Sun V4).
- New Lean: `PhysProof/Foundations/Awareness/{Markers,RichWitness,Thermo,
  RichClassifier,RichBenchmark,Rich}.lean`.
- Aware Sun V4: `PhysProof/Foundations/InformationThermodynamics/{SolarComputeSubstrate,
  GaiaSimulation}.lean`, `PhysProof/Validation/SolarComputeTest.lean`,
  `Papers/aware-sun/index.html`.
- Tooling: `scripts/paper-numbers.py`, `scripts/verify-paper-quotes.py`,
  `META/QUOTE-AUDIT-2026-07-05.md`.
- Open proposal: `prop-2026-07-05-001` (Track B, awaiting Mischa).
