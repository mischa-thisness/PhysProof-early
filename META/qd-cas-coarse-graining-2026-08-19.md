# Quantum-Darwinist redundancy as a coarse-graining measure for complex adaptive systems

**Session 856 (2026-08-19).** Research memo preserving the findings of the
4-agent adversarially-verified research workflow (run `wf_18e6451d-91d`) that
preceded the ClassicalBroadcast brick. The question: can the
`QDarwinismSetup` / `fragmentMutualInfo` / `redundancy` framework model
coarse-grained behaviour in complex adaptive systems (CAS)?

**Verdict: yes, with a precisely bounded scope — and the boundary is
machine-checkable.** The Lean witness is
`PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean`
(`casBroadcastSetup`, s855). This memo records the dictionary, the verified
literature, the five breaking points, and the tiered build path — so the
scope claims survive the session that made them.

---

## 1. Why the framework admits a classical reading at all

Direct read of `Redundancy.lean` (CONFIRMED by the verify agent): the whole
theorem chain — `fragmentMutualInfo`, `minSufficientFraction`, `redundancy`,
`HasQuantumDarwinism`, and the `*_classical` premise family
(`ObjectivitySharpness.lean:144–259`) — consumes only

- `system_entropy : ℝ`, and
- two oracles `S_fragment, S_system_fragment : Finset (Fin N) → ℝ`

subject to nonnegativity and subadditivity. Nothing downstream of the
oracles is quantum. The only quantum residue in the structure is the
`hsystem_entropy` tie to `vonNeumannEntropy ρ_S`. Any entropy functional
satisfying the axioms — Shannon entropy of a classical joint distribution
included — instantiates the algebra.

This is not an accident of our formalization: Zurek (Nat. Phys. 5, 181
(2009), verified verbatim) develops the plateau story so that the *classical*
part is exactly what survives when the state is a perfect classical
broadcast: Shannon I(S:F) never exceeds H_S, and the plateau runs to f ≈ 1.
The 2S terminal rise at f = 1 is the quantum discord term — the
Zwolak–Zurek conservation law I = χ + D (Sci. Rep. 3, 1729 (2013)). The
machine-checked form of that divide is the theorem pair

| quantum (GHZ) | classical (CAS broadcast) |
|---|---|
| `broadcastQubit_full_env_ceiling : I(univ) = 2S` | `casBroadcast_ceiling_eq_S : I(univ) = S` |
| `broadcastQubitPure : PureGlobalState …` | `casBroadcast_not_pure : IsEmpty (PureGlobalState …)` |

## 2. The dictionary (CAS reading of the fields)

| QD notion | CAS notion |
|---|---|
| environment fragment `F : Finset (Fin N)` | coalition of agents / components sampled by an observer |
| pointer observable | the emergent macro-variable (slow variable, order parameter) |
| information plateau | small agent-coalitions suffice to reconstruct the macro-variable (Daniels–Krakauer–Flack decomposability) |
| `minSufficientFraction` | how small a fraction of agents suffices to read the macro-state |
| `redundancy R_δ` | objectivity / robustness of the coarse-grained variable (Flack's "collectively computed macroscopic world") |
| Holevo premise (capacity factor 1) | classicality of the record — each agent carries at most the macro-variable itself |

**Status of the reading: a NEW proposed instantiation.** No peer-reviewed
work applies quantum-Darwinist redundancy quantitatively to classical CAS
data. The docstrings in `ClassicalBroadcast.lean` say so explicitly
(docstring-is-a-proposition, s763). What the literature does supply is the
same *quantity* measured under other names — see §3.

## 3. Verified literature (all numbers checked against the cited source)

- **Zurek 2009**, Nat. Phys. 5, 181, doi:10.1038/nphys1202 — plateau,
  redundancy, classical ceiling at H_S.
- **Zwolak–Zurek 2013**, Sci. Rep. 3, 1729, doi:10.1038/srep01729 —
  I = χ + D; the discord term is the quantum excess.
- **Ollivier–Poulin–Zurek 2004**, PRL 93, 220401 — redundancy = objectivity
  of the pointer coarse-graining.
- **Brandão–Piani–Horodecki 2015**, Nat. Comm. 6, 7908 — plateau generic for
  any quantum dynamics (broadcast structure emerges without assumptions).
- **Touil–Yan–Zurek 2025**, arXiv:2503.14791 — redundancy as multi-observer
  consensus.
- **Korbicz 2021**, Quantum 5, 571 — the MI-plateau is the *weakest* of the
  three roads to objectivity (plateau ⊂ SBS ⊂ strong QD w/ discord); our
  oracle-level plateau claims inherit that weakness.
- **Flack 2017**, Phil. Trans. R. Soc. A 375:20160338 — coarse-graining as
  downward causation; slow variables as collectively computed.
- **Daniels–Krakauer–Flack 2012**, PNAS 109:14259,
  doi:10.1073/pnas.1203021109 — sparse code of conflict: subsets of 1–3
  individuals reconstruct the conflict macro-variable; KL 0.04 vs 0.21 bits
  (sparse vs dense null); 72±8% vs 30±13% predictive accuracy. Population:
  **47 socially mature members of an 84-member group** (not 48 — verified).
- **Puchalla et al. 2005**, Neuron 46:493, doi:10.1016/j.neuron.2005.03.026 —
  retinal population code carries ~10-fold redundancy → R_δ ≈ 10, f_δ ≈ 0.1.
- **Dubuis et al. 2013**, PNAS 110:16301, doi:10.1073/pnas.1315642110 —
  gap-gene positional information. **s858 verification update: the "≈4.2
  bits" figure this memo originally carried matches NO primary statement
  we can reach.** The arXiv v1 (arXiv:1201.0198, 2011, read directly)
  states "I = 4.57 ± 0.02 bits" (small-noise/Gaussian average) and
  "I = 4.97 ± 0.23 bits" (direct estimate); secondary literature
  (arXiv:2312.05963) cites "4.3 bits" for the published decoding map;
  PNAS/Cell/PubMed are 403/blocked from this seat. Five candidate values
  across versions and methods — DO NOT encode any of them in
  `Validation/` until the PNAS 2013 published text is read directly
  (fabrication-refusal precedent s842; the omission in
  CollectiveComputationTest.lean stands).
- **Ciampini et al. 2018**, PRA 98:020101 — measured plateau degradation
  when fragments interact: the non-interacting-fragments assumption is
  load-bearing.
- **Rosas et al. 2020**, PLoS Comput. Biol. 16:e1008289 — synergy-dominated
  emergence: macro-variables carried in the synergy of many parts are
  invisible to every small fragment.

## 4. The five breaking points (non-claims; carried in the Lean file too)

1. **Interacting / adaptive agents** violate the non-interacting-fragments
   assumption. Ciampini measured exactly this degradation. CAS agents
   interact *by definition*; the broadcast instance models only the
   record-holding limit.
2. **Synergy-dominated emergence** (Rosas et al.) is the precise failure
   mode of the redundancy reading: if the macro-variable lives in the
   synergy, every small fragment has I ≈ 0, the plateau never forms, and
   `minSufficientFraction → 1`. The framework *detects* this (that is a
   feature), but the "objectivity = redundancy" reading fails there.
3. **The MI-plateau is Korbicz's weakest road.** Nothing at oracle level
   distinguishes plateau-from-broadcast from plateau-by-accident. Claims
   must stay at "consistent with", never "establishes objectivity".
4. **Strategic agents**: records held by adaptive agents can encode
   conformity (copying each other) rather than objectivity (copying the
   system). MI cannot tell these apart; the CAS literature (Flack's power
   structures) is full of exactly this confound.
5. **The 2S bookkeeping is quantum-only.** Classical instances may use ONLY
   the `*_classical` capacity-factor-1 family; `PureGlobalState` /
   `complementary_redundancy` presuppose global purity, which
   `casBroadcast_not_pure` refutes for the classical broadcast.

## 5. What an honest build needs (the "for free" version is REFUTED)

- (a) There is **no bridge from `FinDist` (ShannonEntropy.lean) to the
  oracles** — no joint-distribution / marginal / mutual-information layer in
  the tree. (Brick F2 target.)
- (b) **Nothing in the tree computes any concrete von Neumann entropy to a
  number** — even `mixedQubit` has only positivity, never `= Real.log 2`.
  A Shannon-pinned `system_entropy` needs the diagonal-entropy bridge
  `vonNeumannEntropy (diagonalDensityOperator p) = H p`. (Brick F1 target;
  would be the tree's first concrete vN-entropy computation.)
- (c) **Vacuity traps**: `sInf ∅ = 0` makes `redundancy = 1/0` junk when the
  threshold set is empty — every theorem needs the `hδ`/`hne` guards the
  house theorems carry; and the `flatChainProbe` shape `R₀ := its own
  redundancy` is self-satisfying (conditional-form).
- (d) The CAS reading is a **proposed instantiation**, and every prose
  surface must say so.

## 6. Tiered build path

1. ✅ **Tier 0 — the witness** (`casBroadcastSetup`, s855): classical
   perfect broadcast at oracle level, general N; plateau-without-ceiling,
   not-pure, Holevo-at-every-fragment, `R_δ = N` extensive redundancy.
2. **Tier 1 — the Shannon bridge** (Brick F): F1 diagonal-entropy bridge,
   F2 `FinDist` joint/marginal/mutualInfo layer; then
   `casBroadcastSetupH (p : FinDist (Fin 2))` with `system_entropy = H p` —
   the first measured-distribution-pinned instance.
3. **Tier 2 — data** (Brick G): `Validation/CollectiveComputationTest.lean`
   with the Daniels–Krakauer–Flack and Puchalla numbers as
   TestablePrediction-scaffolded Measurements + falsifiers, cross-referenced
   to `casBroadcastSetup` — the repo's first classical complex-systems
   benchmark domain.
4. **Tier 3 (open) — beyond broadcast**: correlated-record instances
   (agents copying each other), synergy counterexample (a setup where every
   singleton has I = 0 but I(univ) = S — witnesses breaking point 2 from
   inside the framework), and interaction-degraded plateaus (Ciampini-shaped).

## 7. Repo assets reused / avoided

Reused: `ShannonEntropy.lean` (`FinDist`, `H`, `H_le_log_card` — zero
axioms/sorrys), `CrossEntropyKL.lean` (`gibbs_inequality`), the
`*_classical` family (all `assert_pure_kernel`-guarded), `CausalRecords.lean`
(record-capacity twin, already Hilbert-free), `EmergenceChain.lean` as the
honesty template (open middle held as a field).

Avoided: `DimensionalEmergence` / `ClassicalSequentialGrowth` headline
claims (opaque-Prop placeholders — do not build on them).
