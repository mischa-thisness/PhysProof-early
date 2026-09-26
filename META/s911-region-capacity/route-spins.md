# ROUTE B — gapped spin lattice in a ball of radius R (s911 region-capacity)

## F0 (start) — fresh file, no prior progress. Reading ObjectivityBound, ObjectivitySharpness, QuantumInfoBridge, Redundancy, BekensteinBound.

## F1 — target shape read (ObjectivityBound.lean:340)
- hBek : (N:ℝ)*L ≤ bekensteinBound R E, bekensteinBound R E := 2*π*R*E (BekensteinBound.lean:194). L is the SAME L as hcap (S_fragment F ≤ |F|·L).
- LHS of hBek is a CAPACITY (N·L), state-independent. So E must have a STATE-INDEPENDENT floor ∝ N/R. Consequence (key physics finding):
  an excitation-gap accounting (E measured above each site's ground level, H_k = Δ_k|1><1|) CANNOT discharge hBek: the all-ground state has E = 0 < N·ln2/(2πR).
  The floor must come from GROUND (localization / zero-point / rest) energy — Bekenstein's own convention (E includes rest mass).
- Other premises (hsys, hAL, hcap, hne) are dischargeable on a GHZ-N oracle setup generalizing broadcastQubitSetup (N=2) — to be probed.

## F2 — REUSE: the general-N setup already exists (do NOT build a GHZ-N)
- `casBroadcastSetup N` (ClassicalBroadcast.lean:174): H_E k = ℂ² (one qubit per fragment), ρ_S = mixedQubit, S_F = if F=∅ then 0 else S(mixedQubit), S_SF ≡ S(mixedQubit).
- hAL PROVED: `casBroadcast_arakiLieb N F`. Redundancy PROVED exact: `casBroadcast_redundancy N (1≤N) δ (0≤δ) (δ<1) : redundancy = N`.
- hsys: `mixedQubit_entropy_pos`. hcap with L := S(mixedQubit): split on F=∅, |F|≥1 (same 6 lines as broadcastQubit_objectivity_bound's hcap). hne: {⟨0,_⟩} via `casBroadcast_plateau` (needs 0≤δ).
- L value: `vonNeumannEntropy_mixedQubit : vonNeumannEntropy mixedQubit = Real.log 2` (DiagonalEntropy.lean:318).
- Witness depth caveat (inherited, not strengthened): oracle-level entropies (profile data), global state mixed (`casBroadcast_not_pure`). Shannon-pinned variant `casBroadcastSetupH N p` exists too.

## F3 — PHYSICS: the one premise and its constant (numerics checked in python)
MODEL: N carriers (the N environment qubits), carrier k confined to a cell of radius r_k ≤ R inside the ball B_R. Energy = TOTAL incl. ground/localization/rest energy (Bekenstein's convention), E = Σ_k ⟨H_k⟩ (non-interacting; interactions ≥ 0 also fine).
ONE PREMISE (localization floor, state-independent): H_k ≥ (c / r_k)·1, i.e. every state of carrier k has ⟨H_k⟩ ≥ c/r_k. Standard values:
  c = 2/π  any relativistic quantum in 3D: √(p²+m²) ≥ |p| ≥ (2/π)|x−x_k|⁻¹ ≥ (2/π)/r_k   (Kato's inequality; Herbst 1977)  → 2πc = 4
  c = π/2  1D hard-wall segment of length ℓ ≤ 2r, massless modes ω_n = nπ/ℓ                   → 2πc = π² ≈ 9.87
  c = π    hard-wall 3D cavity Ω ⊆ B_r: λ₁(Ω) ≥ λ₁(B_r) = π²/r² (Dirichlet domain monotonicity) → 2πc = 2π² ≈ 19.74
ALGEBRA: E ≥ Σ c/r_k ≥ N c/R ⇒ 2πRE ≥ 2πc·N ≥ N·L  iff  L ≤ 2πc  ("species condition"). Qubit: ln2 = 0.693 ≤ 4 (Kato) — margin ×5.8; ≤ π² margin ×14.
No packing needed (cells need only lie in B_R). Packing (Σ r_k³ ≤ R³) strengthens to E ≥ c N^{4/3}/R via Hölder — optional.
FAILURE (model can fail, not true-by-construction):
  (a) SPECIES/DEGENERACY: per-carrier capacity L = ln d > 2πc. Segment model with a d-fold degenerate fundamental mode, ℓ = 2R, all carriers in ground state: E = Nπ/(2R) exactly, 2πRE = π²N < N ln d for d > e^{π²} ≈ 19334 (e.g. d = 10^5: ln = 11.51). Ball model: d > e^{2π²} ≈ 3.7e8. Kato route only CERTIFIES d ≤ 54 (ln d ≤ 4). This is the classic "species problem" of the Bekenstein bound.
  (b) EXCITATION-ONLY accounting (H_k = Δ_k|1><1|, ground energy subtracted — the naive reading of "gapped spins"): capacity form fails at the ground state (E=0); even the ENTROPY form S(ρ) ≤ 2πRE fails for Gibbs states with Δ/T > 8.87 (segment gap π/ℓ, ℓ=2R) — S/E ~ (1+x)/Δ diverges as T→0. Max-mixed state passes (ratio 0.14).
     With ground accounting the Gibbs ratio S/(2πRE) never exceeds 0.049.
  (c) leakage (cell not inside B_R: r_k > R), (d) negative interaction/binding energy (E < Σ floors), (e) gravity: E ≥ R/2 (G=1) → collapse; flat-space model invalid.

## F4 — PROBE 1 GREEN: META/s911-region-capacity/probes/routeB_core.lean (first try, 2.8s, zero warnings)
All pure-kernel [propext, Classical.choice, Quot.sound]:
- `ConfinedCarriers N c` structure (R, r, e, r_pos, r_le_R, floor : ∀ k, c / r k ≤ e k), E := Σ e k
- `energy_ge : 0 ≤ c → N*(c/R) ≤ E`
- `capacity_le_bekenstein : 0 ≤ c → L ≤ 2πc → (N:ℝ)*L ≤ bekensteinBound A.R A.E`   ← THE hBek DISCHARGE (N=0 case included)
- `saturated N c R hR` (all cells = ball, all carriers at floor) + `species_violation : 0<N → 2πc < L → ¬ (N*L ≤ bekensteinBound R (saturated..).E)`  ← model CAN FAIL
- `kato_species_ok : log 2 ≤ 2π(2/π)`, `segment_species_ok : log 2 ≤ 2π(π/2)`, `segment_species_breaks : 2π(π/2) < log(10^5)`
- end-to-end failure `example` (1 carrier, 10^5-fold degenerate mode, R=1) and Kato positive `example` for every array.

## F5 — PROBE 2 GREEN: META/s911-region-capacity/probes/routeB_compose.lean (first try, 2.9s, pure kernel)
- `casBroadcast_cap N F` (hcap at L = S(mixedQubit)), `casBroadcast_ne N hN δ hδ0` (hne via singleton plateau)
- `casBroadcast_objectivity_confined N hN δ hδ0 hδ1 (hc : 0 ≤ c) (hspecies : log 2 ≤ 2πc) (A : ConfinedCarriers N c) :
     redundancy (casBroadcastSetup N) δ * ((1-δ) * S) ≤ 2 * bekensteinBound A.R A.E`
  = objectivity_geometrically_bounded with ALL FIVE premises discharged: hsys (mixedQubit_entropy_pos), hAL (casBroadcast_arakiLieb),
    hcap, hne (new 10-line lemmas), hBek (capacity_le_bekenstein). Only physics left: A.floor (inside the structure) + species ineq.
- `casBroadcast_confined_kato` closed form: N(1-δ)ln2 ≤ 4πR·E for every Kato-constant array (no species hypothesis — proved).
- DEGENERATE-MODEL CHECK `kato_floor_slack`: floor alone gives 4πRE ≥ 8N ⇒ the instance is honest but LOOSE (slack ≥ 8/ln2 ≈ 11.5 at δ=0).
  Conclusion adds nothing beyond hBek + trivial ceiling R_δ ≤ N for THIS setup — the geometric bound's content is the capacity bound.
  Physically correct: ordinary matter sits far below Bekenstein; only BHs saturate (BekensteinTest.bekenstein_saturation).

## F6 — PROBE 3 GREEN: META/s911-region-capacity/probes/routeB_spectrum.lean (one fix round: needed `diagonal_weight`; now zero warnings, pure kernel)
The floor premise REPLACED BY A THEOREM for the concrete hard-wall model:
- `diagHam (h : Fin d → ℝ)` real-diagonal op on ℂ^d; `energyExp ρ H := (trace (ρ.op ∘ₗ H)).re`
- `energyExp_diag` : ⟨diag h⟩_ρ = Σ hᵢ·Re⟪eᵢ,ρeᵢ⟫ (via Mathlib LinearMap.trace_eq_sum_inner); `sum_diag_weights` : Σ Re⟪eᵢ,ρeᵢ⟫ = 1
- `energy_floor_diag` : (∀ i, lam ≤ h i) → lam ≤ energyExp ρ (diagHam h)   for EVERY density operator ρ
- `hardWallSpec ℓ n := (n+1)π/ℓ` (massless Dirichlet segment modes); `hardWall_floor ℓ hℓ ρ : π/ℓ ≤ energyExp ρ (diagHam (hardWallSpec ℓ))`
- anti-degeneracy: ground state diag(dirac 0) has energy EXACTLY π/ℓ (floor attained ⇒ species counterexample realizable);
  mixedQubit (broadcast marginal / T→∞ Gibbs) has energy exactly 3π/(2ℓ).

## F7 — PROBE 4 GREEN: META/s911-region-capacity/probes/routeB_e2e.lean (first try; zero warnings after `_k` rename; pure kernel)
- `ConfinedCarriers.ofHardWall R ℓ (hℓ : ∀k, 0<ℓ k) (hℓR : ∀k, ℓ k ≤ 2R) (ρ : Fin N → DensityOperator ℂ²) : ConfinedCarriers N (π/2)`
   — r k := ℓ k/2, e k := energyExp (ρ k) (diagHam (hardWallSpec (ℓ k))), floor DISCHARGED by hardWall_floor (a theorem).
- `casBroadcast_objectivity_hardWall N hN δ hδ0 hδ1 R ℓ hℓ hℓR ρ :
     redundancy (casBroadcastSetup N) δ * ((1-δ)*S) ≤ 2 * bekensteinBound R (Σ k, energyExp (ρ k) (diagHam (hardWallSpec (ℓ k))))`
   NO physics hypothesis left except the model DEFINITION (hard-wall spectrum) and the embedding ℓ_k ≤ 2R. Holds for EVERY carrier state.
- instantiated example: 3 agents, unit segments, unit ball, ρ_k = mixedQubit (the broadcast's own marginals).
- failure example: excitation-only (ground-subtracted) Hamiltonian ⇒ E=0 in ground state ⇒ ¬(N log2 ≤ bekensteinBound R 0) for all N≥1, R.

## F8 — CROSS-ROUTE: sibling Route C probe DirichletMode.lean `dirichlet_mode_wavenumber_ge` compiles GREEN pure-kernel (read-only compile, 18:1x)
(every nontrivial C² Dirichlet mode on [0,L] with f''=−k²f has |k| ≥ π/L, Wronskian proof, no Wirtinger). Composition path: a site whose
Hamiltonian is diagonal in ANY finite family of genuine Dirichlet eigenmodes with ω=|k| gets `∀ i, π/ℓ ≤ ω i` from that theorem, and my
`energy_floor_diag` lifts it to EVERY density operator. Then the physics input shrinks from "the spectrum IS (n+1)π/ℓ" (definition) to
"modes are hard-wall eigenmodes + massless dispersion". Also route-cavity.md F9 has `dirichletModeFreq`/`CavityEmbedding` — same spectrum; merge, don't duplicate.

## F9 — PROBE 4 extended, GREEN, zero warnings, 4/4 pure kernel (routeB_e2e.lean)
- `casBroadcast_objectivity_hardWall_classical` : classical regime (factor 1) R_δ(1-δ)S ≤ bekensteinBound R E — via objectivity_geometrically_bounded_classical
   (ObjectivitySharpness) with hHolevo = casBroadcast_holevo, hcapS from 1 ≤ N. Same hBek discharge.
- `casBroadcast_env_entropy_le_bekenstein` : S_fragment univ ≤ bekensteinBound R E — a Bekenstein inequality DERIVED for a non-gravitating model
   (in-tree before this: only the BH identity bekenstein_saturation in BekensteinTest). No 1≤N needed.
- `hardWall_bekenstein_half` : (N:ℝ) ≤ 2πR·E — first instance of the Bekenstein conjunct of `landauerBekensteinConsistent` (bits form; needs 1 ≤ π²).

## F10 — PLAN (final, ROUTE B)
FILE: new `PhysProof/Foundations/QuantumDarwinism/ConfinedEnvironment.lean` (no Physics/* file imports Foundations/QuantumDarwinism, so it lives here);
register in PhysProof.lean after line 341 (EmergenceChain) so the env-scan gates see it; assert_no_sorry + assert_pure_kernel on every theorem.
Imports: Mathlib, ObjectivityBound, ObjectivitySharpness, ClassicalBroadcast, DiagonalEntropy, Util.AssertPureKernel.
Sections: I ConfinedCarriers + energy_ge + capacity_le_bekenstein (hBek discharge) | II saturated + species_violation + numerics
| III diagHam/energyExp/energy_floor_diag/hardWallSpec/hardWall_floor (+ diagonal_weight, 2 anti-degeneracy examples)
| IV ofHardWall + casBroadcast_objectivity_{confined,hardWall,hardWall_classical} + env_entropy_le_bekenstein + bekenstein_half
| V failure exhibits (species 10^5, excitation-only E=0) + kato_floor_slack.
Doc follow-ups (tracked-file edits, NOT done here): ObjectivityBound.lean:351-355 hBek comment → cite the discharge; BekensteinBound NARRATIVE cross-ref.
DOES NOT touch the opaque axiom `bekenstein_constrains_causet_size` (different claim: causet cardinality ≤ exp(2πRE)).
Upgrade path: compose sibling `dirichlet_mode_wavenumber_ge` (Route C, green) so hardWallSpec's floor is derived from the eigen-ODE.
Est ~420 LOC incl. dashboard header/NARRATIVE/PLAIN/guards. Kernel-checked probe total: 855 lines across 4 files, all green, 0 sorry, 0 warnings.
STATUS: route B COMPLETE.
