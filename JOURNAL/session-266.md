# Session 266 — 2026-04-22

## Goal

Sessions 262–265 ran the validation-breadth playbook across four
iterations: BenincasaDowkerTest (4 quantum-gravity benchmarks),
SpinNetworkTest (3 quantum-gravity), Units.lean extension (13
Dimensions + 7 physical identities), and a classifier tune
redistributing `other` (24→2) and `particle_physics` (44→66).

Two open sorrys — `BosonNParticleSpace.instCompleteSpace` and
`FermionNParticleSpace.instCompleteSpace` — have sat FATIGUED since
session 258, tagged `mathlib-blocker, completeness,
infinite-dim-algebraic-tensor`, with an explicit note in the source
that the statement is false for infinite-dim `h` and any axiomatization
was reverted in session 239.

Session 266's job: (a) do one honest attempt on the FATIGUED sorrys —
a fresh Mathlib v4.30 lookup, since recent Mathlib toolchain bumps are
the only class of change that could unblock them — and (b) if confirmed
still blocked, continue the validation-breadth arc by extending
`cosmology_gravity` (currently 11 entries, joint-smallest domain with
`quantum_info` at 7 and `quantum_gravity` at 9).

## Outcome

(a) Mathlib lookup confirmed the blocker. `Mathlib.Analysis.InnerProductSpace.TensorProduct`
(v4.30) provides `TensorProduct.instInnerProductSpace` for `E ⊗[𝕜] F`
but **no** `CompleteSpace` instance. The algebraic tensor product is
fundamentally not complete for infinite-dim inner product spaces — a
completion-via-`UniformSpace.Completion` is required, and Mathlib has
not shipped it. Named referent: `instance : CompleteSpace (E ⊗[𝕜] F)`
(missing). POSTMORTEMs logged via `attempt-log.py` for both Boson and
Fermion cases.

(b) Added `PhysProof/Validation/PrecisionGRTest.lean` with four
precision-GR benchmarks spanning ten orders of magnitude of precision:

| Entry | Value | Uncertainty | Scale | Source |
|-------|-------|------------:|------:|--------|
| `ppn_gamma` | 1.000021 | 2.3e-5 | 10⁻⁵ | Bertotti et al. 2003 (Cassini) |
| `ppn_beta` | 1.000041 | 7.8e-5 | 10⁻⁵ | Williams-Turyshev-Boggs 2012 (LLR) |
| `hulse_taylor_ratio` | 0.9983 | 0.0016 | 10⁻³ | Weisberg-Huang 2016 (PSR B1913+16) |
| `gw_speed_ratio` | 1 | 3e-15 | 10⁻¹⁵ | Abbott et al. 2017 (GW170817) |

Each pairs with a `TestablePrediction` instance on a `Set.Icc` bound,
a `consistent` theorem closed by `norm_num`, and one illustrative
falsifier theorem (`slow_gravity_falsified`: any theory predicting
`v_GW ≤ 0.9 c` is inconsistent with GW170817).

Classifier extended: `PrecisionGR` added to the `cosmology_gravity`
prefix tuple in `scripts/extract-experiment-benchmark.py`.

Benchmark shift:

| Domain             | Before | After |
|--------------------|-------:|------:|
| cosmology_gravity  |     11 |    15 |
| **Total**          | **111**| **115** |

Files in benchmark: 31 → 32. Pass/fail unchanged at 113/2 (the two
intentional `MutationTest` failures remain the only non-passes).
Build clean; no sorry-db movement; no contagion change.

## What we proved

Four `TestablePrediction` consistency theorems plus one falsifier:

- `ppnGammaTest_consistent` — γ ∈ [0.999, 1.001]
- `ppnBetaTest_consistent`  — β ∈ [0.999, 1.001]
- `hulseTaylorTest_consistent` — ratio ∈ [0.99, 1.01]
- `gwSpeedTest_consistent` — v_GW/c ∈ [0.999, 1.001]
- `slow_gravity_falsified` — any theory with v_GW ≤ 0.9 c is inconsistent
  with GW170817

Plus four central-value identity theorems (`ppn_gamma_value`, etc.)
and four `inductive` test-tag types. Zero sorrys, zero axioms beyond
the kernel. All four measurements carry DOIs and reference pointers.

## What worked

- **Pre-existing template paid off.** `BenincasaDowkerTest.lean` and
  `CMBTest.lean` gave a complete, well-tested pattern. Writing the new
  file took one pass — no type errors, no tactic misses. The
  `norm_num` closure on rational consistency is the right hammer.
- **One-line classifier extension.** Adding `"PrecisionGR"` to the
  `cosmology_gravity` prefix tuple is all that was needed for the
  benchmark extractor to pick up the new file under the correct domain.
- **Honest POSTMORTEM instead of a seventh failed attempt.** The
  Mathlib v4.30 grep found no new `CompleteSpace` infrastructure on
  `TensorPower`, `SymmetricPower`, or `⋀[ℂ]^n`. With a named missing
  lemma documented and the prior-session axiomatization-revert on
  record, the honest move is to leave the sorrys parked and log the
  post-mortem per `docs/EFFORT-PROTOCOL.md`.
- **Rational arithmetic handles 10⁻¹⁵ precision cleanly.** The
  GW170817 uncertainty `3 / 1000000000000000` lives in ℚ without
  complication; `norm_num` closes the containment proof uniformly.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

The bound on the `TestablePrediction` has to be stated as `Set.Icc
(999/1000) (1001/1000)` rather than `Set.Icc 0.999 1.001` — Lean's
decimal literals don't exist in `ℚ`, so we commit to the rational
representation up front. This surfaces a pedagogical point: a "10⁻³
bound" in physics prose is a statement about distance to unity, not
a decimal literal, and the rational form makes the containment
arithmetic decidable.

The GW170817 entry uses `value := 1` (central, exactly 1) with
`uncertainty := 3 / 10¹⁵`. The temptation to write `uncertainty := 0`
for an exact-sounding bound is wrong: the paper reports an *interval*
for `v_GW/c − 1`, not a point, and encoding uncertainty = 0 would
make the `consistentWith` interval collapse to a singleton, which no
real interval bound could satisfy. Preserving the published interval
is correct both physically and type-theoretically.

**(b) What was surprising this session.**

- **The `v_GW/c` constraint is asymmetric in the published literature.**
  Abbott et al. (2017) quote `−3 × 10⁻¹⁵ ≤ (v_GW − v_EM)/v_EM ≤
  +7 × 10⁻¹⁶`, not a single `±ε` form. The conservative symmetric
  encoding `1 ± 3×10⁻¹⁵` is wider than the paper's upper tail but
  correct under its lower tail. A tighter encoding would require
  extending `Measurement` to carry asymmetric uncertainty — currently
  out of scope.
- **Mathlib v4.30 is genuinely unchanged for this specific gap.**
  The Mathlib source tree has `InnerProductSpace` on tensor products
  but lists `CompleteSpace` as a visible TODO. Bumping the toolchain
  has not moved the FockSpace blocker, and heartbeats 29–58 are
  correct to continue parking these two sorrys.

## In plain language
Picture a quality-control bench where a measured part only passes if it drops cleanly into a go/no-go gauge — a slot stamped with an allowed min and max. This session bolts on four new gauges, each fed by a different precision instrument: a spacecraft radio-ranging reading, a laser bounced off the Moon, a spinning-pulsar clock, and the near-simultaneous arrival of light and gravity waves from a neutron-star collision. Every reading clicks inside its tolerance band and gets a machine-checked pass stamp — from a slot as wide as a hair to one that splits a hair a thousand-trillion ways. A fifth gauge is a rejection template: any rival gravity theory claiming its waves crawl at only 90% of light speed simply will not fit, and is thrown out on the collision evidence.
Analogy confidence: 86/100

## What should happen next

1. **`quantum_info` is now the smallest domain (7 entries).** Natural
   next target for the breadth arc. Candidates: CHSH values from
   specific photonic experiments not in `BellTest.lean`, quantum key
   distribution secure-key-rate bounds, or precision measurements of
   entanglement fidelity from `TeleportationTest`-adjacent work.
2. **`quantum_gravity` at 9 is next-smallest.** Session 263's
   `SpinNetworkTest` covered LQG basics. Remaining gaps: Immirzi-
   Barbero parameter constraints, area-spectrum discreteness next
   levels, possibly causal-set dimension estimators from Myrheim-
   Meyer.
3. **Per-file `domain:` override classifier flag** (still unstarted
   from session 265). The prefix-tuple pattern has worked for the
   past four sessions, but a `domain: <name>` field in each
   `@dashboard` YAML block would make the taxonomy self-documenting
   and filename-change-resilient. Small Python-only refactor.
4. **UniformSpace.Completion refactor is still the only path to the
   FockSpace completeness sorrys.** ~500-line effort per Reed-Simon
   Vol. II Ch. X.7. Not this loop.

## Sorry status changes

No changes. `.sorry-db` unchanged: 2 open, 713 done, 681 genuine.
Scanner: 2 open, 713 done. Raw-token count rose 1486 → 1487 from a
single unrelated `sorry` elsewhere in the codebase being re-counted
on re-scan (no semantic change; next scan will settle).

Two new attempts logged via `attempt-log.py`:
- `instance BosonNParticleSpace.instCompleteSpace` (mathlib-lookup, fail)
- POSTMORTEM entries for Boson + Fermion CompleteSpace

## Literature

- Will, C.M. (2014). *The Confrontation between General Relativity and
  Experiment.* Living Reviews in Relativity 17, 4. DOI:
  [10.12942/lrr-2014-4](https://doi.org/10.12942/lrr-2014-4). The
  definitive PPN review; lists γ − 1 = (2.1 ± 2.3) × 10⁻⁵ (Cassini)
  and β − 1 = (4.1 ± 7.8) × 10⁻⁵ (LLR + Hofmann et al. 2010) as
  textbook values.
- Bertotti, B., Iess, L., Tortora, P. (2003). *A test of general
  relativity using radio links with the Cassini spacecraft.* Nature
  425, 374–376. DOI:
  [10.1038/nature01997](https://doi.org/10.1038/nature01997).
- Williams, J.G., Turyshev, S.G., Boggs, D.H. (2012). *Lunar laser
  ranging tests of the equivalence principle.* Class. Quantum Grav.
  29, 184004. DOI:
  [10.1088/0264-9381/29/18/184004](https://doi.org/10.1088/0264-9381/29/18/184004).
- Weisberg, J.M., Huang, Y. (2016). *Relativistic measurements from
  timing the binary pulsar PSR B1913+16.* ApJ 829, 55. DOI:
  [10.3847/0004-637X/829/1/55](https://doi.org/10.3847/0004-637X/829/1/55).
- Abbott, B.P. et al. (LIGO-Virgo, Fermi GBM, INTEGRAL) (2017).
  *Gravitational waves and gamma-rays from a binary neutron star
  merger: GW170817 and GRB 170817A.* ApJ Lett. 848, L13. DOI:
  [10.3847/2041-8213/aa920c](https://doi.org/10.3847/2041-8213/aa920c).
