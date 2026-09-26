# Route A — cavity / box modes (s911 region-capacity)

Checkpoint log, append-per-finding.

## F1 (read) — target shape
- `objectivity_geometrically_bounded` (ObjectivityBound.lean:340) takes hN hsys hL hAL hcap hne and `hBek : (N:ℝ)*L ≤ bekensteinBound R E`; body = `redundancy_le_of_capacity` + linarith. R, E are free reals — NO link to setup. So a witness must produce (R,E) + proof of hBek from a model.
- `bekensteinBound R E := 2*π*R*E` (BekensteinBound.lean:194), a bare def. No S ≤ 2πRE proved anywhere in file (NARRATIVE says so).
- `QDarwinismSetup N` (Redundancy.lean:202): H_S, H_E : Fin N → Type, ρ_S, system_entropy (= vN entropy of ρ_S), S_fragment/S_system_fragment are ORACLE functions (Finset → ℝ) with nonneg + subadditivity only. No energy, no Hamiltonian, no geometry anywhere in the structure. => hBek cannot be derived from a QDarwinismSetup alone; an embedding structure must be ADDED.
- Only in-tree instance: `broadcastQubitSetup : QDarwinismSetup 2` (GHZ oracle profile), L = vN(mixedQubit). `broadcastQubit_objectivity_bound` uses redundancy_le_of_capacity (capacity form), NOT the geometric form.
## F2 (grep) — in-tree box/cavity spectra
- `Computable/HydrogenSpectrum.lean:233` `boxEnergy (n:ℕ) : ℚ := n*n` — NONRELATIVISTIC massive particle-in-box, dimensionless (units of E_1), ℚ-valued, no R/ℓ dependence. NOT usable for a massless-mode gap ω ≥ π/ℓ (wrong dispersion: E∝n²/ℓ², and E_1 unit hides ℓ). Only reusable as a pattern.
- No cavity / Dirichlet-Laplacian / standing-wave / Wirtinger content anywhere in PhysProof (grep of Dirichlet|cavity|standing wave|particle in a box|square well: all hits unrelated — Dirichlet forms in CorrelationDecay, Dirichlet approximation in CyclicUniverse).
- => the lowest-mode bound is NOT an existing theorem; it must be built (cheap: explicit spectrum; expensive: Wirtinger).
## F3 (read) — DiagonalEntropy.lean gives the general-N record setup for free
- `diagonalDensityOperator (p : FinDist (Fin n))` + `vonNeumannEntropy_diagonal : vN(diag p) = H p` (proved, s858).
- `casBroadcastSetupH (N) (p : FinDist (Fin 2)) : QDarwinismSetup N` (DiagonalEntropy.lean:249): ρ_S = diag p, S = H p, S_F = if F=∅ then 0 else H p, S_SF = H p. This IS the classical-broadcast record state ρ = Σ_i p_i |i⟩⟨i|_S ⊗ |i…i⟩⟨i…i|_E, for ARBITRARY N and arbitrary p. Each env fragment marginal = diag(p₀,p₁) => excitation prob of fragment k's mode = p.prob 1 => mean energy E = p.prob 1 · Σ_k ω_k. This is the natural carrier for Route A (general N, not just the N=2 GHZ oracle).
- `vonNeumannEntropy_mixedQubit : vN mixedQubit = log 2`, `uniformTwo`, `H_uniformTwo` available.
## F4 (read) — ClassicalBroadcast.lean already discharges hAL/hne/redundancy for general N at p = uniform
- `casBroadcastSetup N` (ClassicalBroadcast.lean:174, ρ_S = mixedQubit), `casBroadcast_arakiLieb` (:290, = hAL), `casBroadcast_plateau` (:199, gives hne), `casBroadcast_redundancy N hN δ hδ0 hδ1 : redundancy = N` (:373, EXACT, general N). Mixed global state (NOT PureGlobalState, `casBroadcast_not_pure`).
- For the Shannon-pinned `casBroadcastSetupH N p` only the plateau is proved (DiagonalEntropy.lean:269); hAL/hcap/hne/redundancy for general p are NOT in tree yet — each is a ~5–40-line mirror of the casBroadcast proofs with `vonNeumannEntropy mixedQubit` → `H p` and positivity `0 < H p` as the extra hypothesis.
## F5 (grep Mathlib) — lowest-mode THEOREM is buildable, not present
- No `Wirtinger` / Poincaré-inequality anywhere in Mathlib (grep: 0 hits).
- Pieces exist: `tsum_sq_fourierCoeffOn` (Parseval on (a,b], Fourier/AddCircle.lean:475) + `fourierCoeffOn_of_hasDerivAt` (:599, c_n(f) in terms of c_n(f') with boundary term f b − f a). Route for Dirichlet–Wirtinger ∫₀^ℓ|f'|² ≥ (π/ℓ)²∫₀^ℓ|f|² when f 0 = f ℓ = 0: phase-twist h(x) = f(x)·e^{-iπx/ℓ} (h(0)=h(ℓ)=0, so boundary term vanishes); f' e^{-iπx/ℓ} = h' + (iπ/ℓ)h has coefficients i(2n+1)π/ℓ·c_n(h), |2n+1| ≥ 1, Parseval twice. No odd extension needed. Est. 200–350 LOC in-house (MemLp/IntervalIntegrable side conditions dominate).
- Mathlib `Real.binEntropy` API present: `binEntropy_two_inv`, `binEntropy_le_log_two`, `binEntropy_eq_log_two : binEntropy p = log 2 ↔ p = 2⁻¹` (BinaryEntropy.lean:69/157/162).
- PhysProof `H` / `FinDist` live in Foundations/InformationTheory/ShannonEntropy.lean:108/155 (`H d = ∑ negMulLog (d.prob i)`), `H_nonneg` :170.
## F6 (grep) — no localization-energy theorem elsewhere
- Robertson `uncertainty_principle` (Physics/Quantum/HilbertSpaceQM.lean:329) is for BOUNDED observables only — cannot give ⟨|p|⟩ ≥ c/R for a localized massless particle. Not reusable for Route A.
- `Validation/QuantumGravity/BekensteinTest.lean`: BH saturation bekensteinBound(2M,M) = 4πM² (identity), not a region-embedding of fragments.
- `bekenstein_constrains_causet_size` (Pregeometry/CausalSet.lean) is an opaque statement-only axiom; Route A neither uses nor discharges it.
## F7 (PROBE a1_core.lean — GREEN, 2.9s, pure kernel [propext, Classical.choice, Quot.sound])
- Proved: `two_pi_R_recordEnergy_ge` (π²·q·N ≤ bekensteinBound R (q·Σω) under DirichletConfined R ω — R CANCELS), `hBek_of_confined` (L ≤ π²q ⇒ N·L ≤ 2πRE), `log_two_lt_pi_sq_half` (ln2 < π²/2; margin ≈ 7.12×), `hBek_uniform_record`.
- Proved: `casBroadcast_objectivity_in_cavity (N) (hN : 1 ≤ N) δ hδ0 hδ1 R hR ω hconf` — objectivity_geometrically_bounded INSTANTIATED on the general-N `casBroadcastSetup N` with hsys (mixedQubit_entropy_pos), hAL (casBroadcast_arakiLieb), hcap (L = vN mixedQubit, 6-line case split), hne ({0} on plateau), hBek (derived) ALL DISCHARGED. Only remaining hypothesis: the named premise `DirichletConfined R ω := ∀ k, π/(2R) ≤ ω k`.
- Proved: `casBroadcast_cavity_closed` — with R_δ = N evaluated: N·(1−δ)·ln 2 ≤ 2·bekensteinBound R ((1/2)·Σω).
- Concrete `example` N=3, ω ≡ π/(2R) (premise with EQUALITY) elaborates.
- Honesty: E = recordEnergy (1/2) ω is NOT chosen — it is the mean occupation energy of the state casBroadcastSetup models (each fragment marginal diag(½,½) ⇒ ⟨n_k⟩ = ½); the only freedom is ω, and hBek holds for EVERY R>0 and EVERY confined ω.
## F8 (PROBE a2_failure.lean — GREEN, 2.9s, all four pure kernel) — the witness CAN FAIL, kernel-checked
- (F1) `unconfined_breaks_objectivity N hN R hR`: modes at π/(40R) (segment 40R ≫ diameter 2R) ⇒ the objectivity CONCLUSION is FALSE on casBroadcastSetup N at δ=0 (R_0 = N via casBroadcast_redundancy; N·ln2 > π²N/20). `unconfined_not_confined`: premise fails there. Thresholds (q=½, ω=π/ℓ): hBek fails iff ℓ > π²R/ln2 ≈ 14.24R; conclusion fails iff ℓ > 2π²R/ln2 ≈ 28.5R. (First draft used ℓ=20R and linarith correctly REFUSED — I had dropped the factor 2 in `2 * bekensteinBound`; the kernel caught the arithmetic slip.)
- (F2a) `dilute_hBek_fails`: record occupation q = e^{-20}, modes AT the fundamental π/(2R) (premise holds with EQUALITY): hBek fails for EVERY L satisfying hcap (hcap on a singleton forces L ≥ H(p) ≥ 20e^{-20} > π²e^{-20}).
- (F2b) `dilute_breaks_objectivity`: DirichletConfined holds AND the objectivity conclusion is FALSE on `casBroadcastSetupH N (diluteDist 20)` at δ=0. Needed new `casBroadcastH_minSufficientFraction` / `casBroadcastH_redundancy` (R_δ = N for any p with 0 < H p) — proved in probe, 45-line mirror of ClassicalBroadcast.lean:322–376.
- (F3) `species_breaks_margin`: d-level fragment with degenerate lowest level, d = 3^10: ln d > π²(d−1)/d (species problem; general threshold d ≳ e^{π²} ≈ 1.9e4). Outside the qubit-fragment QDarwinismSetup, arithmetic only.
- Physical reading of (F2): the naive S ≤ 2πRE fails for weakly-excited gapped modes (S/E ~ ln(1/q)/ω → ∞) — Route A's hBek is valid ONLY above an occupation threshold q* (h(q*) = π²q*, q* ≈ 1.4e-4 at ℓ = 2R; exact condition L ≤ π²q). This is the honest scope of the witness.
## F9 (PROBE a3_spectrum.lean — GREEN, 3.2s; one intentional sorry = Wirtinger)
- Layer T PROVED pure-kernel: `dirichletModeFreq ℓ n := (n+1)π/ℓ`, `dirichletMode ℓ n x := sin(ω_n x)`, `dirichletMode_zero`, `dirichletMode_end` (u(ℓ)=0 via sin_int_mul_pi), `dirichletMode_hasDerivAt`, `dirichletMode_eigen` (u'' = −ω²u), `dirichletModeFreq_ge_fundamental`, `structure CavityEmbedding N {R ℓ hR hℓ hℓR : ℓ ≤ 2R, mode : Fin N → ℕ}`, and `CavityEmbedding.confined : DirichletConfined M.R M.ω` — THE PREMISE BECOMES A THEOREM for every explicit-spectrum embedding.
- Layer W: `dirichlet_wirtinger` stated (sorry, hard lemma; plan = phase-twist + Mathlib Parseval/`fourierCoeffOn_of_hasDerivAt`). `dirichlet_eigen_freq_ge` (EVERY Dirichlet eigenmode u''=−ω²u, u≢0, has ω ≥ π/ℓ) PROVED from Wirtinger by `integral_mul_deriv_eq_deriv_mul` — axioms [propext, sorryAx(Wirtinger only), choice, Quot.sound].
- Residual trust after Layer T: that the fragment's mode is one of the (n+1)π/ℓ family (i.e. the spectrum is complete); Layer W removes it for 1-D. 3-D regions: slab reduction (region of circumscribing radius R ⊂ slab of width 2R; apply 1-D Wirtinger along one axis + Fubini) — not probed, priced separately.
## F10 (PROBE a4_gibbs.lean — GREEN, 2.8s, pure kernel) — the all-regime repair (Casini-flavoured)
- `gibbsTwo x : FinDist (Fin 2)` (thermal two-level distribution), `crossEntropy_gibbsTwo : crossEntropy p (gibbsTwo x) = p₁·x + log(1+e^{-x})`, `H_le_gibbs : H p ≤ p₁·x + log(1+e^{-x})` via in-house `gibbs_inequality` (CrossEntropyKL.lean:204) — REUSE, no new analysis.
- `hBek_gibbs_corrected R hR ω hconf p : N·H p ≤ bekensteinBound R (recordEnergy p₁ ω) + N·log(1+e^{-π²})` for EVERY record distribution p (β = 2πR plays the modular/Unruh-like temperature 1/(2πR)).
- `gibbs_correction_small : log(1+e^{-π²}) ≤ e^{-π²}` (≈ 5.2e-5 nats per fragment).
- `casBroadcastH_objectivity_corrected N hN p hH δ hδ0 hδ1 R hR ω hconf : R_δ·(1−δ)·S ≤ 2·(2πRE + N·log(1+e^{-π²}))` — all of hAL/hcap/hne discharged on casBroadcastSetupH N p for ARBITRARY nondegenerate p; only hconf remains.
- Consistency with F8: in the dilute regime the correction term dominates (N·5e-5 ≫ N·H(e^{-20}) ≈ N·4e-8), so the corrected theorem is true exactly where the uncorrected conclusion is false. The uncorrected hBek is the corrected one with the correction dropped, valid iff L ≤ π²q.
## F11 (PROBE a5_energy_trace.lean — GREEN, 2.6s, pure kernel; one retry: toMatrix lemma needed a `diagRealOp_apply` simp lemma)
- `diagRealOp h` (real-diagonal Hamiltonian on EuclideanSpace ℂ (Fin n)), `trace_diagonal_energy : Re Tr(diag(p)∘diag(h)) = Σ pᵢhᵢ`, `occupationHamiltonian ω := diag(0, ω)`, `fragment_energy_eq : Re Tr(ρ_k H_k) = p₁ω`, `recordEnergy_eq_sum_trace : recordEnergy p₁ ω = Σ_k Re Tr(diag(p)∘H_k)`.
- => E is a COMPUTED quantum expectation of the occupation Hamiltonian in the fragment marginal diag(p) that casBroadcastSetupH is built from (same p that fixes ρ_S = diag p and S = H p). No freedom to choose E; only ω, bounded below by the premise/theorem.
- Witness-depth caveat (honest): QDarwinismSetup carries no fragment density operators, so the identification "fragment k's marginal = diag p" is the construction of casBroadcastSetupH (its S_fragment oracle = H p = vN(diag p)), not a field the setup exposes. Same oracle depth as every existing instance.
## F12 (PROBE a6_wirtinger_plan.lean — GREEN after 1 retry, 2.5s, pure kernel) — Wirtinger build de-risked
- Proved: `twist ℓ f x := f x · e^{-iπx/ℓ}`, `twist_zero`, `twist_end`, `norm_twist : ‖twist‖ = |f|`, and the KEY coefficient step `coeff_deriv : h ℓ = h 0 → c_n(h') = (2πin/ℓ)·c_n(h)` (n ≠ 0) straight from Mathlib `fourierCoeffOn_of_hasDerivAt` (boundary term killed by hper) — 10 lines.
- Parseval `hasSum_sq_fourierCoeffOn hℓ hg` elaborates at the needed shape (interval (0,ℓ], ℂ-valued, MemLp on Ioc).
- Remaining Wirtinger steps (unprobed): twist derivative (product rule), c_0(h') = 0 via FTC, linearity of fourierCoeffOn for h' + (iπ/ℓ)h, |2n+1| ≥ 1 on ℤ, `hasSum_le` comparison, MemLp of continuous functions on Ioc. Revised estimate: 150–250 LOC, one session, low-moderate risk.
## F13 (PROBE a7_ghz_cavity.lean — GREEN after 1 retry, 3.2s, pure kernel) — PURE-state QD record in a cavity
- `broadcastQubit_objectivity_in_cavity R hR ω hconf` : objectivity_geometrically_bounded on the GHZ instance `broadcastQubitSetup` (PureGlobalState-consistent) with E = recordEnergy (1/2) ω (GHZ env marginals = I/2 ⇒ ⟨n_k⟩ = ½). hAL/hcap re-proved inline (copies of the anonymous goals inside broadcastQubit_objectivity_bound — production should EXTRACT them to named lemmas), hne = `broadcastQubit_singleton_meets_half 0`, hBek derived.
- `broadcastQubit_cavity_closed` : ln 2 ≤ 2·bekensteinBound R ((1/2)·Σω) with R_½ = 2 and S = ln 2 evaluated (broadcastQubit_redundancy, broadcastQubitSetup_system_entropy).
- Retry cause: my standalone re-derivation of hBek_uniform_record needed an explicit N·ln2 ≤ N·π²/2 step (nlinarith would not find the product); production reuses the a1 proof.
## F14 (cross-route read) — Route C's sibling probe DISCHARGES my Layer-W sorry for eigenmodes
- `probes/DirichletMode.lean` (Route C, not mine) — `dirichlet_mode_wavenumber_ge (L k) (hL) (f) (hf : ContDiff ℝ 2 f) (hode : ∀ x, f'' x = -(k²) f x) (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Icc 0 L, f x ≠ 0) : π/L ≤ |k|` — I re-ran it: GREEN, pure kernel, 0 sorry. Wronskian invariants give k·f(x) = f'(0)·sin(kx) ⇒ sin(kL)=0 ⇒ |k|L ∈ πℤ∖{0}.
- => For the EIGENMODE gap (all Route A needs) Wirtinger is NOT required; `dirichlet_eigen_freq_ge` can be re-proved from this (hode is global on ℝ — a mild strengthening; any C² solution on [0,L] extends). Wirtinger stays only for the Rayleigh-quotient / arbitrary-wavepacket version and the 3-D slab reduction. Revised plan: Layer W = Route C's lemma (~110 LOC, done), Wirtinger demoted to optional.
## F15 — failure regime table (for the plan)
- dilute records: uncorrected hBek ⟺ L ≤ π²q (ℓ = 2R); with tight L = h(q) fails for q < q* ≈ 1.4e-4; conclusion fails when (1−δ)h(q) > 2π²q (kernel: q = e^{-20}, δ = 0).
- unconfined modes: hBek fails for ℓ > π²R/ln2 ≈ 14.2R; conclusion fails for ℓ > 2π²R/ln2 ≈ 28.5R (kernel: ℓ = 40R).
- phase velocity v < c: gap πv/ℓ; at ℓ = 2R, q = ½ need v ≥ 2ln2/π² · c ≈ 0.14c.
- species / d-level fragments with degenerate lowest level: fails for d ≳ e^{π²} ≈ 1.9e4 (kernel: d = 3^10).
- zero modes (Neumann/periodic): ω = 0 ⇒ E = 0, fails for all R.
- lumped sub-wavelength resonators (transmons): outside the model; back-of-envelope 5 GHz register needs R ≥ ln2·c/(πω) ≈ 2.1 mm for excitation-only hBek (NOT kernel-checked); below that only rest mass (the forbidden vacuous escape) rescues Bekenstein.
## STATUS: route complete — 7 own probes GREEN (a1–a7), 1 intentional sorry (a3 Wirtinger, now superseded for eigenmodes by Route C's lemma). Final plan delivered via StructuredOutput.
## F16 (PROBE a8_end_to_end.lean — GREEN first try, 2.9s, pure kernel) — premise-free headline
- `objectivity_in_cavity (M : CavityEmbedding N) (hN : 1 ≤ N) δ hδ0 hδ1 : redundancy (casBroadcastSetup N) δ * ((1-δ)*S) ≤ 2 * bekensteinBound M.R (recordEnergy (1/2) M.ω)` — := casBroadcast_objectivity_in_cavity … M.confined. NO hypothesis beyond embedding data (R, ℓ ≤ 2R, mode indices).
- Concrete `threeModeCavity : CavityEmbedding 3` (R=1, ℓ=2, modes 0,1,2) + example instantiation elaborates.
