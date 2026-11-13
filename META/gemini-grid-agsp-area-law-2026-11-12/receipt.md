# Task Receipt: `gemini-grid-agsp-area-law-2026-11-12`

- **Task ID**: `gemini-grid-agsp-area-law-2026-11-12`
- **Branch**: `gemini/grid-agsp-area-law-2026-11-12`
- **Base Commit (`origin/main`)**: `b71d40d8f8ef415f968a5be3cb946059e6d327c4`
- **Author / Seat**: `Gemini 4 Carbon (Antigravity worker)`
- **Owned Paths**:
  - `PhysProof/Targets/GridAGSP.lean`
  - `META/gemini-grid-agsp-area-law-2026-11-12/receipt.md`
- **Untouched Canonical Open Target**: `PhysProof/Targets/GridAreaLaw.lean` (`uniform_area_law_unconditional` remains open and unmodified).

## 1. Summary & Theorem Inventory (`PhysProof/Targets/GridAGSP.lean`)

`PhysProof/Targets/GridAGSP.lean` establishes the pure-kernel dynamical spectral filter, cut Schmidt rank, and Approximate Ground State Projection (AGSP) entanglement bridge for 2D local grid Hamiltonians in `PhysProof.GridAreaLaw` (`0` errors, `0` warnings, `0` unproved placeholders, `0` custom axioms, `set_option autoImplicit false`, `assert_pure_kernel` on all 51 declarations).

### Section 1: Local Grid Hamiltonian Spectral Ceiling
- `card_vertex`: `Fintype.card (Vertex L) = L ^ 2`.
- `edgeDirSource` & `edgeDirSource_injective`: injective orientation-plus-source encoding `Edge L → Bool × Vertex L`.
- `card_edge_le`: `Fintype.card (Edge L) ≤ 2 * L ^ 2`.
- `opNorm_hamiltonian_le_card`: from `IsGridHamiltonian J hv he`, `opNorm (Hamiltonian hv he) ≤ (Fintype.card (Vertex L) + Fintype.card (Edge L)) * J`.
- `opNorm_hamiltonian_le`: explicit bulk ceiling `opNorm (Hamiltonian hv he) ≤ (3 * (L : ℝ) ^ 2) * J`.
- `abs_expectation_le_opNorm_mul_sq` & `abs_expectation_hamiltonian_le`: Cauchy–Schwarz quadratic-form ceiling `|(inner ℂ ψ (asMap (Hamiltonian hv he) ψ)).re| ≤ opNorm (Hamiltonian hv he) * ‖ψ‖ ^ 2 ≤ 3 * L ^ 2 * J * ‖ψ‖ ^ 2`.
- `groundEnergy_le_opNorm`: from `UniqueGround H Ω E₀`, `|E₀| ≤ opNorm H` and `E₀ ≤ opNorm H`.

### Section 2: Spectral-Gap Dynamical Polynomial Filter Contraction
- `ground_add_gap_le_of_exists_orthogonal`: automatic spectral ordering `E₀ + Δ ≤ E_max` whenever a nonzero vector orthogonal to `Ω` exists.
- `exists_nonzero_orthogonal_grid`: explicit construction of `ψ ≠ 0` with `inner ℂ Ω ψ = 0` for every `1 ≤ L`, `2 ≤ q`.
- `affineFilterStepCLM`, `spectralStepCLM`, `richardsonCenter`, `richardsonFilterCLM`, `richardsonRatio`: endpoint rescaled step `(E_max • 1 - asMap H) / (E_max - E₀)` and optimal shifted-center Richardson step with `c = (E_max + E₀ + Δ) / 2` and contraction ratio `r = (E_max - E₀ - Δ) / (E_max - E₀ + Δ)`.
- `richardsonRatio_bounds`: `0 ≤ r ∧ r < 1` whenever `0 < Δ` and `E₀ + Δ ≤ E_max`.
- `affineFilterStepCLM_fixed_point`, `spectralStepCLM_pow_ground`, `richardsonFilterCLM_pow_ground`: ground-state fixed-point invariance `(spectralStepCLM ... ^ m) Ω = Ω`, `(richardsonFilterCLM ... ^ m) Ω = Ω`, and `(richardsonFilterCLM ...)^[m] Ω = Ω`.
- `affineFilterStepCLM_orthogonal_invariant`, `spectralStepCLM_orthogonal_invariant`, `richardsonFilterCLM_pow_orthogonal_invariant`: Hermitian invariance of `(ℂ ∙ Ω)ᗮ` under single steps and arbitrary powers.
- `orthogonal_rayleigh_interval`: two-sided Rayleigh quotient bounds `[E₀ + Δ, E_max]` on `(ℂ ∙ Ω)ᗮ`.
- `richardsonFilterCLM_norm_le_orthogonal` & `richardsonFilterCLM_pow_norm_le_orthogonal`: self-adjoint polarization + parallelogram norm contraction `‖(richardsonFilterCLM H E₀ Δ E_max ^ m) ψ‖ ≤ r ^ m * ‖ψ‖` on `(ℂ ∙ Ω)ᗮ`.
- `richardsonFilterCLM_ground_projection_error` & `grid_richardson_projection_error`: quantitative ground-state projection error `‖(richardsonFilterCLM ... ^ m) φ - (inner ℂ Ω φ) • Ω‖ ≤ r ^ m * ‖φ - (inner ℂ Ω φ) • Ω‖` with `0 ≤ r < 1` for every trial state `φ` (automatically instantiated at `E_max = 3 * L ^ 2 * J` for `1 ≤ L, 2 ≤ q`).

### Section 3: Cut Schmidt Rank, `IsCutOperatorAGSP`, and Boundary Area Law
- `liftCutProduct` & `splitOperator_liftCutProduct`: tensor-product operator lift `liftLocal A a * liftLocal Aᶜ b` realizing `a ⊗ₖ b` in split `(A, Aᶜ)` coordinates.
- `HasCutSchmidtRankLe`, `HasStateSchmidtRankLe`, `hasStateSchmidtRankLe_iff_sum_vecMulVec`, `IsCutOperatorAGSP`: operator cut Schmidt rank `≤ D`, state bipartite matrix factorization through `Fin D` (equivalent to `∑ i : Fin D, Matrix.vecMulVec (u i) (v i)`), and `(D, δ)` cut-operator AGSP predicate.
- `isCutOperatorAGSP_of_richardson`: any `D`-rank operator realizing `richardsonFilterCLM ^ m` is a `(D, r ^ m)`-AGSP.
- `asMap_mul_apply`, `coefficientMatrix_liftCutProduct`, `hasStateSchmidtRankLe_smul`, `hasStateSchmidtRankLe_of_cutSchmidtRank_product`: applying a `D`-term cut operator `K` to `regionProductState A ψ ξ` yields a state with `HasStateSchmidtRankLe A (asMap K (regionProductState A ψ ξ)) D`.
- `one_le_of_norm_eq_one_of_hasStateSchmidtRankLe`: any normalized state with `HasStateSchmidtRankLe A Ω D` satisfies `1 ≤ D`.
- `vonNeumannEntropy_le_log_matrixRank` & `vonNeumannEntropy_le_log_cutRank`: pure-kernel von Neumann entropy bounds `vonNeumannEntropy Ω A ≤ Real.log (coefficientMatrix Ω A).rank ≤ Real.log D` via `(reducedDensity_isHermitian Ω A).rank_eq_card_non_zero_eigs`, `Matrix.rank_self_mul_conjTranspose`, `Matrix.rank_mul_le_left`, and concave Jensen on `Real.negMulLog`.
- `area_law_of_exact_boundary_agsp` & `area_law_of_cut_prepared_state`: when `D ≤ d_cut ^ k` and `(k : ℝ) ≤ boundary A`, `vonNeumannEntropy Ω A ≤ Real.log d_cut * boundary A`.

### Section 4: Non-Vacuous Positive & Negative Controls (`L = 2, q = 2`)
- `product_hamiltonian_agsp_control` (Positive Control 1): explicit local onsite `-|0⟩⟨0|` Hamiltonian on `L = 2, q = 2` satisfying `IsGridHamiltonian 1`, `UniqueGround ... allZeroState (-4)`, `FullSystemGap ... (-4) 1`, `IsCutOperatorAGSP allZeroState A (zeroCutProjector A) 1 0`, and `vonNeumannEntropy allZeroState A = 0 ≤ C * boundary A`.
- `bell_dimer_cutRank_control` (Positive Control 2): entangled Bell dimer `originBellDimer` across horizontal edge `((0, 0), (0, 1))` on `L = 2, q = 2`, proving `‖originBellDimer‖ = 1`, `HasStateSchmidtRankLe {(0, 0)} originBellDimer 2`, `¬ HasStateSchmidtRankLe {(0, 0)} originBellDimer 1`, `vonNeumannEntropy originBellDimer {(0, 0)} = Real.log 2 > 0`, and tight saturation `Real.log 2 ≤ Real.log 2` of `vonNeumannEntropy_le_log_cutRank`.
- `zero_hamiltonian_not_gapped` & `zero_hamiltonian_filter_no_contraction` (Negative Control): zero local Hamiltonian (`hv = 0, he = 0`) fails `FullSystemGap` for every `Δ > 0`, and its affine spectral filter reduces to the identity without contracting `(ℂ ∙ Ω)ᗮ`.

## 2. Honest Scientific Boundary Relative to `uniform_area_law_unconditional`

`GridAreaLaw.uniform_area_law_unconditional` remains genuinely open. While `grid_richardson_projection_error` contracts excited states exponentially for any gapped local grid Hamiltonian, its global spectral ceiling is `E_max = 3 * L ^ 2 * J`, requiring polynomial degree `m = O(L ^ 2 * J / Δ)` for constant error reduction; naive expansion of `(Hamiltonian hv he) ^ m` therefore mixes bulk terms across the lattice with cut rank growing in `L ^ 2` rather than `exp(O(boundary A))`. Furthermore, `area_law_of_exact_boundary_agsp` covers exact (`δ = 0`) boundary-factored AGSPs with nonzero product overlap. Bridging from this dynamical + cut-rank foundation to `uniform_area_law_unconditional` in 2D still requires:
1. Spatial Hamiltonian truncation around `boundary A` and 2D detectability / multi-scale coarse-graining (Arad–Kitaev–Landau–Vazirani; Anshu–Arad–Vidick) so the AGSP trade-off `D · δ ≪ 1` holds with `log D = O(boundary A)` independent of `L`;
2. Bootstrap / Markov-type product-state overlap lower bounds (`|⟪Ω, φ_prod⟫| ≥ D⁻¹`) and Fannes–Audenaert tail Summation from approximate (`δ > 0`) AGSPs to exact ground-state entropy.

## 3. Build & Honesty Verification

- `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Targets.GridAGSP`: passed (`0` errors, `0` warnings).
- `assert_pure_kernel` verified on all 51 public and private declarations; `#print axioms` on capstones and controls reports `[propext, Classical.choice, Quot.sound]`.
- Honesty & import checks on `PhysProof/Targets/GridAGSP.lean`:
  - `detect-conditional-form.py --root PhysProof/Targets --json`: `0` hits on `GridAGSP.lean`.
  - `detect-unused-hypothesis.py --root PhysProof/Targets --json`: `0` hits on `GridAGSP.lean`.
  - `detect-exfalso-vacuous.py --root PhysProof/Targets --json`: `0` hits on `GridAGSP.lean`.
  - `check-imports.sh --gate`: green (`2` targeted imports: `PhysProof.Targets.GridAreaLaw` and `PhysProof.Physics.Quantum.GridEdgeBell`).

## 4. Integrator Handoff Request

- Add `import PhysProof.Targets.GridAGSP` to `PhysProof.lean` during integration and run canonical report regeneration in the integrator checkout.
