# Einselection, Coarse-Grained

**Status:** V1.0 · 2026-08-21 · LIVE
**Slug / URL:** `/einselection-coarse-grained` → physproof.thisness.us/einselection-coarse-grained
**Interactive companion:** `/darwinism` (the kernel-graded simulator)
**License:** CC-BY-SA 4.0 (co-authorship per `Claude.Nature.md`)

## Thesis

Einselection says which states survive the environment; quantum Darwinism is
einselection made quantitative at the level observers actually occupy —
coarse-grained fragments of the environment. The paper assembles the full
classical anatomy of the I(S:F) plot from the kernel-checked
`QuantumDarwinism` subtree:

- **The quantum/classical divide, theorem-paired**: GHZ plateau + 2S ceiling
  + purity (`broadcastQubit_full_env_ceiling`, `broadcastQubitPure`) against
  classical plateau-without-ceiling + provable non-purity
  (`casBroadcast_ceiling_eq_S`, `casBroadcast_not_pure`); the gap is the
  discord term of Zwolak–Zurek I = χ + D, and Holevo classicality holds
  everywhere classically (`casBroadcast_holevo_all`) while failing exactly at
  the quantum ceiling.
- **The redundancy bracket [1, N]**: all-redundancy (`casBroadcast_redundancy`
  = N) vs all-synergy (`synergy_redundancy` = 1 — a macro-bit hidden in the
  parity of N records is invisible to every proper coalition,
  `synergy_I_proper`). The framework DETECTS synergy-dominated emergence
  (Rosas et al. 2020) rather than misreporting it as objectivity. The N = 0
  corner genuinely admits purity while violating Araki–Lieb — witnessed
  (`synergyBroadcastZeroPure`) and refuted (`synergy_zero_violates_arakiLieb`)
  rather than hypothesized away.
- **Three closures of the declared/computed gap**: the circuit verification
  (`ghz_reduced_system`: the oracle's ρ_S equals the marginal of the in-kernel
  (|000⟩+|111⟩)/√2 state), the first computed von Neumann entropy of a named
  state (`vonNeumannEntropy_mixedQubit` = log 2 via the charpoly-multiset
  bridge), and the Shannon-pinned instance (`casBroadcastSetupH`) whose
  entropy tie is a theorem.
- **The CAS reading as a stated proposal**: fragments = agent coalitions,
  pointer variable = collectively computed macro-variable (Flack), R_δ = its
  objectivity. First classical complex-systems benchmark
  (`CollectiveComputationTest.lean`: Daniels–Krakauer–Flack 72±8% vs 30±13%
  Measurements + KL ratio theorem + Popper falsifier) plus the five breaking
  points, one of them (synergy) witnessed in-tree. No position that any
  biological or social system is quantum.
- **The live figure**: `/darwinism` — four pinned closed-form formulas, a
  seven-item self-check against the kernel at every page load (fail-loud),
  sInf-degeneracy corners surfaced as the same guards the Lean hypotheses
  carry, three labeled trust tiers.

## Lean anchors (built clean against the full library)

| File | Content |
|------|---------|
| `Foundations/QuantumDarwinism/Einselection.lean` | einselection theorem, no-broadcast of superpositions, predictability sieve |
| `Foundations/QuantumDarwinism/Redundancy.lean` | QDarwinismSetup, fragmentMutualInfo, minSufficientFraction, redundancy |
| `Foundations/QuantumDarwinism/ObjectivityBound.lean` | GHZ instance, plateau/ceiling, R½ = 2, StrongQD witness (s841–856) |
| `Foundations/QuantumDarwinism/BroadcastCircuit.lean` | the circuit verification: ghz_reduced_system (s856) |
| `Foundations/QuantumDarwinism/ClassicalBroadcast.lean` | classical broadcast: plateau w/o ceiling, not-pure, R = N (s855) |
| `Foundations/QuantumDarwinism/SynergyBroadcast.lean` | synergy counterexample: R = 1, the honest N = 0 corner (s858) |
| `Foundations/QuantumDarwinism/DiagonalEntropy.lean` | diagonal bridge, vonNeumannEntropy_mixedQubit, casBroadcastSetupH (s856–858) |
| `Foundations/QuantumDarwinism/SpectrumBroadcast.lean` | StrongQuantumDarwinism structure; the discord vacuity admission (s797 retag) |
| `Foundations/InformationTheory/JointDistribution.lean` | FinDist marginals, mutualInfo, hypothesis-free bounds (s856) |
| `Validation/CollectiveComputationTest.lean` | DKF Measurements + falsifier + N = 47 / N = 10 cross-refs (s856) |
| `Validation/QuantumInfo/QuantumDarwinismTest.lean` | Chen 2019 fidelities as ℚ Measurements + falsifier |

## Figures

1. Fig. 1 — the redundancy bracket: three kernel-checked profiles (quantum
   broadcast / classical broadcast / synergy), inline SVG
2. Fig. 2 — stylized still of the simulator with the self-check strip,
   inline SVG
3. The live figure — `/darwinism` itself (linked, not embedded)

## Publishing

HTML-first (no TeX pipeline); figures are inline SVG in `index.html`.
`refs.bib` is the citation ledger. Bundler
`scripts/bundle-einselection-coarse-grained-paper.js` →
`dashboard/src/assets/einselection-coarse-grained-paper.js`; route
`/einselection-coarse-grained` in `dashboard/src/index.js` + PP_PAPERS entry
in `client-app.js` (registered s859). Re-run the bundler after every
`index.html` edit, then `make deploy`.

## Version history

- **V1.0** (2026-08-21, session 859) — first publication, on Mischa's
  request ("generate a paper on the QD coarse graining einselection and
  include this sim"). Compiles the s841–s858 arc; no new Lean modules and
  no new permanent sorrys (admissions carried by existing in-tree tags).
