---
name: qd_cas_arc_landed
description: "s856 — the QD/CAS arc: GHZ circuit verified in-kernel, classical divide theorem pair, first concrete vN entropy computation, first classical complex-systems benchmark, /darwinism page; Tier 3 open"
metadata: 
  node_type: memory
  type: project
  originSessionId: 6b95ee6d-958b-4627-afb9-8d38962198d7
  modified: 2026-08-20T15:10:48.925Z
---

**Session 856 (2026-08-19).** Seven bricks, all sorry-free, in
`PhysProof/Foundations/QuantumDarwinism/` + siblings:

- `broadcastQubit_redundancy = 2` and `broadcastQubit_strongQD` (first
  `StrongQuantumDarwinism` witness) in `ObjectivityBound.lean`.
- `BroadcastCircuit.lean`: **`ghz_reduced_system : ghzDensity.traceRight
  = mixedQubit`** — the (|000⟩+|111⟩)/√2 state built in-kernel, its
  marginal proved equal to the oracle's declared ρ_S. Kernel-pure. Also
  `DensityOperator.op_injective` (ext principle — candidate for promotion
  into DensityOperator.lean, still pending).
- `ClassicalBroadcast.lean`: `casBroadcastSetup N` + the quantum/classical
  divide as a THEOREM PAIR (`casBroadcast_ceiling_eq_S` = S vs GHZ 2S;
  `casBroadcast_not_pure` vs `broadcastQubitPure`); `casBroadcast_redundancy
  = N`. CAS reading is a NEW proposed instantiation — scope contract in
  `META/qd-cas-coarse-graining-2026-08-19.md` (5 breaking points).
- `DiagonalEntropy.lean`: **`vonNeumannEntropy_diagonal = H p`** — the
  tree's first concrete vN entropy computation. Route:
  `LinearMap.IsSymmetric.roots_charpoly_eq_eigenvalues` +
  `Matrix.charpoly_diagonal` (charpoly-multiset bridge over choice-ordered
  eigenvalues). `JointDistribution.lean`: FinDist marginals/mutualInfo,
  hypothesis-free bounds. `casBroadcastSetupH`: first
  measured-distribution-pinned setup.
- `Validation/CollectiveComputationTest.lean`: first classical
  complex-systems benchmark (Daniels–Krakauer–Flack 72±8% vs 30±13%;
  KL point values as ℚ defs per the no-stated-uncertainty rule;
  cross-refs at N=47 and N=10). Dubuis gap-gene 4.2 bits OMITTED —
  ± unverifiable (paywalls); encode only if confirmed.
- `/darwinism` dashboard page (live, self-checking against the kernel
  oracles at N=2, s=0).

**Tier 3 landed (s858):** `SynergyBroadcast.lean` — parity profile, 8
pure-kernel theorems: I(S:F)=0 at EVERY proper coalition,
`synergy_redundancy = 1`; with `casBroadcast_redundancy = N` the pair
brackets the classical range. The N=0 corner ADMITS purity
(`synergyBroadcastZeroPure`) while violating Araki–Lieb — hence `0 < N`
on the headliners. `op_injective` promoted to DensityOperator.lean.
**`vonNeumannEntropy_mixedQubit = Real.log 2`** — first computed vN
entropy of a named state (op_injective + one defeq `change`; WithLp is
transparent). Imports ratchet back to 50 (ClassicalBroadcast +
BroadcastCircuit narrowed). Gap-gene number: matches NO reachable
primary (arXiv v1: 4.57±0.02 / 4.97±0.23; secondary: 4.3; memo said
4.2) — stays out of Validation/ until PNAS text is read.

**Still open:** correlated-record instances; Ciampini-shaped interaction
degradation; the vacuous `classicalCorrelation` repair (SpectrumBroadcast
s797 tag — needs conditional states + measured conditional entropy);
PNAS-verified gap-gene encoding.
Related: [[measure_the_subject_not_the_neighbour]].
