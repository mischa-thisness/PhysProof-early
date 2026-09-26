# Route C (reuse in-tree) — region-capacity witness for hBek
Started 2026-09-25. Agent: route-intree subagent. Findings appended as established.

## F1 (read) ObjectivityBound.lean — premise inventory on the existing GHZ instance
- `broadcastQubit_objectivity_bound` (ObjectivityBound.lean:604) ALREADY discharges hsys, hAL, hcap, hne for
  `broadcastQubitSetup : QDarwinismSetup 2` at δ=1/2, L = vonNeumannEntropy mixedQubit (= log 2 by
  `vonNeumannEntropy_mixedQubit`, DiagonalEntropy.lean, s858). Only hBek is missing for a full geometric instance.
  The hAL/hcap/hne proofs are INLINE `?_` goals inside that theorem — not named lemmas; a witness file must
  either re-prove them or (better) the plan extracts them as named lemmas (read-only here: plan only).
- So for the GHZ instance hBek reads: 2·log 2 ≤ 2πRE  ⇔  RE ≥ log2/π ≈ 0.2206.
- NOTE S_fragment is an ORACLE (Redundancy.lean:224) — H_E k dims are NOT tied to S_fragment in the structure.
  Therefore "L = log dim H_E" cannot be derived for an arbitrary setup; hcap must stay per-instance.
## F2 (read) BekensteinBound.lean — bekensteinBound := 2πRE is a def; no inequality S ≤ 2πRE proved for any
  system (NARRATIVE says so). bekensteinMaxStates = exp(2πRE). Nothing to reuse beyond pos/mono.
## F3 (read) BekensteinTest.lean — `bh_entropy_saturates_bekenstein M : 4πM² = bekensteinBound (2M) M`
  is a pure `ring` identity (π cancels). It bounds NOTHING about a quantum system; S_BH is a def.
  Reusing it for hBek = RELABELLING: pick R=2M, E=M, then hBek ⇔ N·L ≤ S_BH(M) = 4πM², which is itself an
  unproved premise (environment capacity ≤ BH entropy) — moves the premise, doesn't derive it.
## F4 (read) Targets/HolographicEntropy.lean — `casini_bekenstein_from_relative_entropy : CasiniBoundHolds`
  is an OPAQUE placeholder axiom; its `_unconditional` companion is flagged VACUOUS (s579). Not reusable.
  BUT: the finite-dim content of Casini (ΔS ≤ ΔK from relative-entropy positivity / Gibbs variational
  principle) is a genuine finite-dim theorem — check whether qRelativeEnt_nonneg / Klein exists in tree.
## F5 (read) Pregeometry: CausalSet `bekenstein_constrains_causet_size` = opaque axiom; FaithfulEmbedding/Sprinkling
  carry opaque placeholders; CausalRecords caps observers by |causalFuture| (order currency, no R/E). Nothing reusable
  for hBek.
## F6 (read) Awareness/Thermo.lean `WithinBekenstein` / `bfThermo_bekenstein`: DECLARED ℚ dossier (10^12 bits ≤
  2.5e43·1kg·0.1m). This is exactly the vacuous-escape shape (declared R, M chosen to fit). Not a witness.
  SolarComputeSubstrate `sunBekensteinCapacity_bits` = stored literal. Same class.
## F7 (read) Computable/HydrogenSpectrum.lean `boxEnergy n = n²` is in units of E_1 = π²/(2mL²): the 1/L² (R) dependence
  is DIVIDED OUT, ℚ-valued. HarmonicOscillator.lean: (n+½)ω eigenstates proved, but ω is not tied to any region size.
  Neither supplies an R-dependent energy floor. No Wirtinger / Dirichlet-eigenvalue lower bound anywhere in tree or
  Mathlib (grep: 0 hits). HilbertSpaceQM `uncertainty_principle` is Robertson for BOUNDED observables only (x,p unbounded).
## F8 (read) GENERAL-N INSTANCES EXIST: `casBroadcastSetup N` (ClassicalBroadcast.lean:174) with
  `casBroadcast_arakiLieb` (hAL, all F), `casBroadcast_plateau` (→ hne), `casBroadcast_I_empty`,
  `casBroadcast_redundancy : R_δ = N`. hcap at L = log 2 is NOT a named lemma yet (trivial case split).
  `synergyBroadcastSetup N` also general-N. `vonNeumannEntropy_mixedQubit : S(mixedQubit) = Real.log 2`
  (DiagonalEntropy.lean:318) pins L = log 2 exactly.
## F9 (read) REAL REUSABLE ENTROPY≤ENERGY THEOREM: `gibbs_inequality (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
  H p ≤ crossEntropy p q` (Foundations/InformationTheory/CrossEntropyKL.lean:204). With q = Gibbs(β=2πR, ε) this is the
  finite/classical Casini bound H(p) ≤ 2πR·⟨ε⟩_p + log Z(2πR) — a GENUINE theorem; the only relabelled input is the
  modular temperature β = 2πR (Bisognano–Wichmann), and log Z is the explicit correction/failure term.
## F10 PROBE 1 GREEN — probes/RegionCapacityCore.lean (exit 0, 0 errors, 0 sorry; output in RegionCapacityCore.out)
  - `confined_capacity_le_bekenstein` : ∀ env : ConfinedQubitEnv N, N·log 2 ≤ bekensteinBound env.R env.branchEnergy
    PROVED (premise: `confinement : ∀ k, π/R ≤ ω k`; E := (∑ω)/2 branch/uniform-broadcast energy).
  - `casBroadcast_objectivity_confined` : full instantiation of objectivity_geometrically_bounded on
    casBroadcastSetup N for ALL N ≥ 1, 0 ≤ δ < 1 — hsys/hAL/hcap/hne/hBek ALL discharged. #print axioms =
    [propext, Classical.choice, Quot.sound] (PURE KERNEL).
  - `casBroadcast_observers_le_energy_size` : N·(1-δ)·log 2 ≤ 4πR·E (nondegenerate: R_δ = N exactly).
  - FAILURE theorems proved: `hBek_fails_subwavelength` (πRω < log 2 ⇒ hBek false, all N ≥ 1),
    `hBek_counterexample` (R=1, ω=1/10, N=2), `species_violation` (d = 10^9-level carrier with
    confinement at equality: log d > 2πR·E_mix; uses exp 1 < 2.7182818286, π < 3.15). Pure kernel.
  - New helper lemmas needed (not in tree): casBroadcast_hcap (L = log 2), casBroadcast_hne, log_two_lt_pi_sq.
## F11 PROBE 2 GREEN — probes/RegionCapacityRoutes.lean (exit 0; the ONLY sorry is the hard lemma; output .out)
  (A) Schwarzschild: `horizon_hBek_iff` shows hBek at (R_s(M), M) ⇔ N·L ≤ S_BH(M) by ONE `rw` with
      bh_entropy_saturates_bekenstein => VERDICT: RELABELLING (premise moved into "each bit occupies ≥ 4 ln 2 ℓ_P²",
      which IS the 1/4 law). `horizonBits_fit` (N = ⌊S_BH/log 2⌋₊, Nat.floor_le) pure kernel.
      Failure: `planck_pixel_violates` — one bit per Planck AREA at M=1: ⌊16π⌋·log2 > 4π. Pure kernel.
  (B) `finite_casini_bound` PROVED PURE KERNEL from in-tree gibbs_inequality:
      ∀ p : FinDist α, H p ≤ bekensteinBound R ⟨ε⟩_p + log Σ_j exp(-(2πR)·ε_j).
      Genuine for every p; relabelled input = β = 2πR (Bisognano–Wichmann); log Z = explicit correction.
  (C) `dirichlet_mode_wavenumber_ge` (hard lemma, sorry): nontrivial f'' = -k² f, f(0)=f(L)=0 ⇒ π/L ≤ |k|.
      `DirichletModeEnv.confinement` DERIVES the floor π/(2R) (diameter box); `dirichlet_capacity_le_bekenstein`
      arithmetic core proved (π²/2 ≥ log 2); `casBroadcast_objectivity_dirichlet` end-to-end, axioms = kernel + sorryAx
      (only from the hard lemma).
## F12 HARD LEMMA PROVED — probes/DirichletMode.lean (exit 0; #print axioms = [propext, Classical.choice, Quot.sound])
  `dirichlet_mode_wavenumber_ge (L k) (hL : 0 < L) (f) (hf : ContDiff ℝ 2 f) (hode : ∀ x, f'' x = -(k²)·f x)
    (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Icc 0 L, f x ≠ 0) : π / L ≤ |k|`
  Proof (~110 lines, 2nd attempt): Wronskian invariants A = f'cos(kx)+k f sin(kx), B = k f cos(kx) − f' sin(kx)
  have zero derivative (is_const_of_deriv_eq_zero) ⇒ k·f(x) = f'(0)·sin(kx); k=0 branch: f affine ⇒ f≡0 (genuine
  contradiction with hne, uses exfalso — make exfalso may flag; restructure with absurd if so); k≠0: sin(kL)=0 ⇒
  kL = nπ, n ≠ 0 (Real.sin_eq_zero_iff, Int.one_le_abs). NO ODE-uniqueness theorem needed.
  => the confinement floor is a THEOREM about a concrete spectrum (1-D Dirichlet box), not a premise.
## F13 END-TO-END CLOSED — probes/RegionCapacityClosed.lean (exit 0, 0 errors, 0 sorryAx; output .out)
  Contains: finite_casini_bound, horizon relabelling (A), proved hard lemma, DirichletModeEnv,
  `fundamentalModeEnv N R hR` (VACUITY CHECK: the model is inhabited for every N, R>0 — sin(πx/2R) with
  ContDiff/ODE/boundary/nonvanishing all proved), `fundamentalModeEnv_energy` (E = N·π/(4R): floor attained),
  `casBroadcast_objectivity_dirichlet_closed` : ∀ N ≥ 1, env : DirichletModeEnv N, 0 ≤ δ < 1,
     R_δ·(1-δ)·S ≤ 2·bekensteinBound env.R env.branchEnergy — NO premise left but the model data. PURE KERNEL.
  Concrete `example` at N=3, R=1, δ=1/2 elaborates.
## F14 Exhaustive check: the ONLY in-tree statements of shape X ≤ bekensteinBound are (i) BekensteinBound.lean:217
  monotonicity, (ii) landauerBekensteinConsistent (a def, never instantiated), (iii) bh_entropy_le_bekenstein (ring
  identity), (iv) ObjectivityBound's system_entropy_le_bekenstein (conditional on dim ≤ exp(2πRE) premise).
  => Route C verdict: NO pre-existing theorem bounds a concrete system's entropy/capacity by 2πRE. Reuse supplies
  the SETUP side completely (casBroadcast lemmas, mixedQubit value) and the Gibbs inequality; the physics (energy
  floor ~1/R) had to be added — now a proved theorem (F12), not a premise.
## F15 HONESTY CAVEATS found while refuting my own witness
  - REGIME: on casBroadcastSetup, S(ρ_S) = L = log 2, so the capacity/geometric bound is SLACK vs the trivial
    ceiling R_δ ≤ N (redundancy_le_card_env). The witness instantiates every premise but is not the binding
    constraint there. bellPairSetup (ObjectivitySharpness) saturates the capacity step at δ=0 (L = S/2); its
    hAL/hcap/hne are inline (unnamed) and hBek needs S(mixedTwoQubit) ≤ π² via vonNeumannEntropy_le_log_finrank
    (log 4 < π²). A BINDING-regime witness needs a multi-bit system (S > 2L/(1-δ)): no such instance in tree.
  - branchEnergy := (∑ω)/2 is a DEFINITION (ensemble expectation computed by hand): QDarwinismSetup is oracle-level
    and carries no Hamiltonian. Energy is additive, so it depends only on single-carrier marginals (½ for broadcast,
    GHZ and maximally-mixed alike) — hence E_actual = E_capacity for these states; for skewed macro-bit p(1) ≪ ½,
    capacity-form hBek at the ACTUAL energy fails (lossy capacity currency) — finite_casini_bound is the
    entropy-currency fix.
  - Setup↔cavity identification is by the shared index Fin N only (witness depth).
  - 1-D model: region = interval of radius R (diameter [0,2R]); 3-D ball needs domain monotonicity (not built).
  - Two-level truncation of each mode (0/1 occupation) is a model choice; unbounded bosonic occupation breaks L=log 2.
  - The proved hard lemma uses `exfalso` in the k=0 branch on a GENUINE contradiction; `make exfalso` may flag it.
## F16 PLAN (final, returned via StructuredOutput)
  New files: PhysProof/Physics/Quantum/DirichletBox.lean (hard lemma + quantization kL ∈ πℤ∖0 + sin-mode lemmas,
  ~200 LOC) and PhysProof/Foundations/QuantumDarwinism/RegionCapacity.lean (DirichletModeEnv, branchEnergy,
  confinement theorem, dirichlet_capacity_le_bekenstein, fundamentalModeEnv(+energy), casBroadcast_hcap/hne,
  casBroadcast_objectivity_dirichlet_closed, observers_le_energy_size, failure theorems, finite_casini_bound,
  guards ~450 LOC). Optional: horizon relabelling section only if a Validation import is acceptable
  (precedent: Holography/AreaTheorem.lean imports BekensteinTest). Total ≈ 650 LOC; ≈ 400 already in probes.
  Probes: RegionCapacityCore (green, pure), RegionCapacityRoutes (green, 1 sorry = hard lemma), DirichletMode
  (green, pure), RegionCapacityClosed (green, pure, 0 sorry, end-to-end). DONE.
