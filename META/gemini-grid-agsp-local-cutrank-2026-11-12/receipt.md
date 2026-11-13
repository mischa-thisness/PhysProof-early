# Task Receipt: `gemini-grid-agsp-local-cutrank-2026-11-12`

- **Task ID**: `gemini-grid-agsp-local-cutrank-2026-11-12`
- **Branch**: `gemini/grid-agsp-local-cutrank-2026-11-12`
- **Reviewed Predecessor Commit (`HEAD` base)**: `62c0da52fec073d28262484f9af8ef3b15417879` (task `gemini-grid-agsp-area-law-2026-11-12`, branch `gemini/grid-agsp-area-law-2026-11-12`, selected per `AGENTS.md` Rule 1 because this module directly imports and extends `PhysProof/Targets/GridAGSP.lean` introduced in `62c0da52fec073d28262484f9af8ef3b15417879`)
- **Registry Dependency**: `--dependency gemini-grid-agsp-area-law-2026-11-12`
- **Author / Seat**: `Gemini 4 Carbon (Antigravity worker)`
- **Owned Paths**:
  - `PhysProof/Targets/GridAGSPLocalHamiltonian.lean`
  - `META/gemini-grid-agsp-local-cutrank-2026-11-12/receipt.md`
- **Untouched Predecessor & Canonical Targets**:
  - `PhysProof/Targets/GridAGSP.lean` (untouched; owned by `gemini-grid-agsp-area-law-2026-11-12`)
  - `PhysProof/Targets/GridAreaLaw.lean` (untouched; `uniform_area_law_unconditional` remains open and unmodified)

## 1. Summary & Exact Declaration Inventory (`PhysProof/Targets/GridAGSPLocalHamiltonian.lean`)

`PhysProof/Targets/GridAGSPLocalHamiltonian.lean` (1,283 lines in `namespace PhysProof.GridAreaLaw`) builds the pure-kernel algebraic operator cut-rank calculus across a spatial bipartition `(A, Aᶜ)`, derives explicit boundary-bond cut-rank and `IsCutOperatorAGSP` bounds for degree-`m` Richardson spectral-gap polynomial filters, and constructs two non-product, genuinely entangled interacting Bell-dimer positive controls on `L = 2, q = 2` (`0` errors, `0` warnings, `0` `sorry`, `0` custom axioms, `60` declarations total = `11` definitions + `49` theorems [`47` public, `2` private], with `assert_no_sorry` on all `49` theorems and `assert_pure_kernel` on all `60` declarations).

### Section 1: Algebraic Operator Cut-Rank Calculus Across `(A, Aᶜ)` (29 Public Theorems)
- **Cut-product algebraic identities**:
  - `liftCutProduct_zero_left`: `liftCutProduct A 0 b = 0`
  - `liftCutProduct_zero_right`: `liftCutProduct A a 0 = 0`
  - `liftCutProduct_one_one`: `liftCutProduct A 1 1 = 1`
  - `liftLocal_eq_liftCutProduct`: `liftLocal A a = liftCutProduct A a 1`
  - `liftLocal_compl_eq_liftCutProduct`: `liftLocal Aᶜ b = liftCutProduct A 1 b`
  - `smul_liftCutProduct`: `c • liftCutProduct A a b = liftCutProduct A (c • a) b`
  - `liftCutProduct_mul_liftCutProduct`: `liftCutProduct A a₁ b₁ * liftCutProduct A a₂ b₂ = liftCutProduct A (a₁ * a₂) (b₁ * b₂)` (proved via `splitOperator_injective A` and `Matrix.mul_kronecker_mul`)
  - `splitOperator_sum`: `splitOperator A (∑ i ∈ s, f i) = ∑ i ∈ s, splitOperator A (f i)`
- **Zero, identity, region-local, and bulk-decoupled bounds**:
  - `hasCutSchmidtRankLe_zero`: `HasCutSchmidtRankLe A (0 : Operator L q) 0`
  - `hasCutSchmidtRankLe_zero_of_nat`: `HasCutSchmidtRankLe A (0 : Operator L q) D`
  - `hasCutSchmidtRankLe_one`: `HasCutSchmidtRankLe A (1 : Operator L q) 1`
  - `hasCutSchmidtRankLe_liftCutProduct`: `HasCutSchmidtRankLe A (liftCutProduct A a b) 1`
  - `hasCutSchmidtRankLe_liftLocal`: `HasCutSchmidtRankLe A (liftLocal A a) 1`
  - `hasCutSchmidtRankLe_liftLocal_compl`: `HasCutSchmidtRankLe A (liftLocal Aᶜ b) 1`
  - `hasCutSchmidtRankLe_of_supportedOn_subset`: `SupportedOn K S → S ⊆ A → HasCutSchmidtRankLe A K 1`
  - `hasCutSchmidtRankLe_of_supportedOn_subset_compl`: `SupportedOn K S → S ⊆ Aᶜ → HasCutSchmidtRankLe A K 1`
  - `hasCutSchmidtRankLe_bulk_add`: `HasCutSchmidtRankLe A (liftLocal A hA + liftLocal Aᶜ hAc) 2`
  - `hasCutSchmidtRankLe_supported_bulk`: `SupportedOn H_A A → SupportedOn H_Ac Aᶜ → HasCutSchmidtRankLe A (H_A + H_Ac) 2`
  - `hasCutSchmidtRankLe_affine_supported_bulk`: `SupportedOn H_A A → SupportedOn H_Ac Aᶜ → HasCutSchmidtRankLe A (α • 1 + β • (H_A + H_Ac)) 2` (merges `α • 1` into `(α • 1_A + β • mA) ⊗ 1_{Aᶜ}` so identity-shifted bulk Hamiltonians retain cut-rank `≤ 2`)
- **Scalar multiplication, subadditivity, and submultiplicativity**:
  - `hasCutSchmidtRankLe_smul`: `HasCutSchmidtRankLe A K D → HasCutSchmidtRankLe A (c • K) D`
  - `hasCutSchmidtRankLe_neg`: `HasCutSchmidtRankLe A K D → HasCutSchmidtRankLe A (-K) D`
  - `hasCutSchmidtRankLe_add`: `HasCutSchmidtRankLe A K₁ D₁ → HasCutSchmidtRankLe A K₂ D₂ → HasCutSchmidtRankLe A (K₁ + K₂) (D₁ + D₂)` (via `Fin.addCases`)
  - `hasCutSchmidtRankLe_sub`: `HasCutSchmidtRankLe A K₁ D₁ → HasCutSchmidtRankLe A K₂ D₂ → HasCutSchmidtRankLe A (K₁ - K₂) (D₁ + D₂)`
  - `hasCutSchmidtRankLe_mono`: `HasCutSchmidtRankLe A K D₁ → D₁ ≤ D₂ → HasCutSchmidtRankLe A K D₂`
  - `hasCutSchmidtRankLe_sum`: `HasCutSchmidtRankLe A (∑ x ∈ S, K x) (∑ x ∈ S, d x)`
  - `hasCutSchmidtRankLe_sum_const`: `HasCutSchmidtRankLe A (∑ b ∈ S, K b) (S.card * d_bond)`
  - `hasCutSchmidtRankLe_mul`: `HasCutSchmidtRankLe A K₁ D₁ → HasCutSchmidtRankLe A K₂ D₂ → HasCutSchmidtRankLe A (K₁ * K₂) (D₁ * D₂)` (reindexing `Fin D₁ × Fin D₂` via `finProdFinEquiv.symm`)
  - `hasCutSchmidtRankLe_pow`: `HasCutSchmidtRankLe A K D → ∀ m, HasCutSchmidtRankLe A (K ^ m) (D ^ m)`
  - `asMap_mul_and_pow`: `asMap (K₁ * K₂) = (asMap K₁).comp (asMap K₂) ∧ asMap (K₁ ^ m) = asMap K₁ ^ m`

### Section 2: Boundary-Cut Rank Bounds for Degree-`m` Richardson Filters (5 Definitions, 13 Public Theorems, 2 Private Lemmas)
- **Matrix realization of `richardsonFilterCLM`**:
  - Definitions: `affineFilterStepMatrix`, `richardsonStepMatrix`
  - `richardsonStepMatrix_eq_one_sub`: when `E_max - E₀ + Δ ≠ 0`, `richardsonStepMatrix H E₀ Δ E_max = 1 - ((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) • (H - (E₀ : ℂ) • 1)`
  - `asMap_affineFilterStepMatrix`, `asMap_richardsonStepMatrix`, `asMap_richardsonStepMatrix_pow`: `asMap (richardsonStepMatrix H E₀ Δ E_max ^ m) = richardsonFilterCLM H E₀ Δ E_max ^ m`
- **General boundary-bond Richardson AGSP bounds**:
  - `hasCutSchmidtRankLe_affineFilterStepMatrix`: `HasCutSchmidtRankLe A (affineFilterStepMatrix H c E₀) (2 + S.card * d_bond)`
  - `hasCutSchmidtRankLe_richardsonStepMatrix`: `HasCutSchmidtRankLe A (richardsonStepMatrix H E₀ Δ E_max) (2 + S.card * d_bond)`
  - `hasCutSchmidtRankLe_richardsonStepMatrix_pow`: `HasCutSchmidtRankLe A (richardsonStepMatrix H E₀ Δ E_max ^ m) ((2 + S.card * d_bond) ^ m)`
  - `richardson_boundary_isCutOperatorAGSP`: for `H = H_A + H_Ac + ∑ b ∈ S, h_bond b` with `SupportedOn H_A A`, `SupportedOn H_Ac Aᶜ`, and pointwise bond cut-rank `≤ d_bond`, `K_m = richardsonStepMatrix H E₀ Δ E_max ^ m` satisfies `(1)` `HasCutSchmidtRankLe A K_m ((2 + S.card * d_bond) ^ m)`, `(2)` `asMap K_m Ω = Ω`, `(3)` `‖asMap K_m ψ‖ ≤ (richardsonRatio E₀ Δ E_max) ^ m * ‖ψ‖` on `(ℂ ∙ Ω)ᗮ`, and `(4)` `IsCutOperatorAGSP Ω A K_m ((2 + S.card * d_bond) ^ m) ((richardsonRatio E₀ Δ E_max) ^ m)`
- **Square-grid specialization (`IsGridHamiltonian`)**:
  - Definitions: `boundaryEdges`, `gridBulkInterior`, `gridBulkExterior`
  - Private helpers: `forwardAdjacent_coord_sum`, `not_forwardAdjacent_symm`
  - `card_boundaryEdges_eq_boundary`: `((boundaryEdges A).card : ℝ) = boundary A`
  - `hasCutSchmidtRankLe_pair_crossing` & `hasCutSchmidtRankLe_of_boundaryEdge`: every two-site operator supported on a crossing edge `e ∈ boundaryEdges A` satisfies `HasCutSchmidtRankLe A h (q ^ 2)`
  - `hamiltonian_boundary_decomposition`: splits `Hamiltonian hv he` into `gridBulkInterior A hv he` (`SupportedOn ... A`), `gridBulkExterior A hv he` (`SupportedOn ... Aᶜ`), and `∑ e ∈ boundaryEdges A, he e`
  - `grid_hamiltonian_richardson_isCutOperatorAGSP`: for any `1 ≤ L`, `2 ≤ q`, `IsGridHamiltonian J hv he` with `UniqueGround` and `FullSystemGap` (`0 < Δ`), the `m`-step Richardson matrix at `E_max = 3 * L ^ 2 * J` is an explicit `((2 + (boundaryEdges A).card * q ^ 2) ^ m, (richardsonRatio E₀ Δ E_max) ^ m)` cut-operator AGSP with `((boundaryEdges A).card : ℝ) = boundary A` and `0 ≤ r < 1`

### Section 3: Non-Product Entangled Bell-Dimer Positive Controls on `L = 2, q = 2` (6 Definitions, 5 Public Theorems)
- **Definitions**: `stateProjector`, `originCornerCut`, `bellDimerParentHamiltonian`, `localBellDimerOnsite`, `localBellDimerInteraction`, `localBellDimerHamiltonian`
- **Theorems**:
  - `hasCutSchmidtRankLe_stateProjector`: `HasStateSchmidtRankLe A Ψ r → HasCutSchmidtRankLe A (stateProjector Ψ) (r * r)`
  - `originBellDimer_overlap_zeroProduct_ne_zero`: `inner ℂ originBellDimer (regionProductState originCornerCut (Ket.basis (fun _ => 0)) (Ket.basis (fun _ => 0))) ≠ 0` (`= 1 / √2 ≠ 0`)
  - `bellDimer_richardsonStep_eq_projector`: `richardsonRatio 0 1 1 = 0 ∧ richardsonStepMatrix bellDimerParentHamiltonian 0 1 1 = stateProjector originBellDimer`
  - `bellDimer_parent_hamiltonian_agsp_control` (**Positive Control A**): for `bellDimerParentHamiltonian = 1 - |Φ⁺⟩⟨Φ⁺|`, proves `UniqueGround ... originBellDimer 0`, `FullSystemGap ... originBellDimer 0 1`, Rayleigh ceiling `E_max = 1`, `IsCutOperatorAGSP originBellDimer originCornerCut K₁ 4 0` in `m = 1` step, `¬ HasCutSchmidtRankLe originCornerCut K₁ 1` (by contradiction with `vonNeumannEntropy originBellDimer originCornerCut = Real.log 2 > 0` via `area_law_of_exact_boundary_agsp`), and `vonNeumannEntropy originBellDimer originCornerCut ≤ Real.log (2 : ℕ) * boundary originCornerCut`
  - `local_bellDimer_grid_agsp_control` (**Positive Control B**): for the nearest-neighbor `localBellDimerHamiltonian` (`IsGridHamiltonian 2`), proves `UniqueGround ... originBellDimer 0`, `FullSystemGap ... originBellDimer 0 1`, and `IsCutOperatorAGSP originBellDimer originCornerCut (richardsonStepMatrix localBellDimerHamiltonian 0 1 4 ^ m) (6 ^ m) ((3 / 5 : ℝ) ^ m)` across `originCornerCut` from its single active crossing bond `originHorizEdge` of cut-rank `≤ 4`

## 2. Honest Scientific Boundary Relative to `uniform_area_law_unconditional`

`GridAreaLaw.uniform_area_law_unconditional` remains unmodified and genuinely open. `grid_hamiltonian_richardson_isCutOperatorAGSP` proves that every `m`-step global Richardson filter has cut-rank at most `(2 + |boundaryEdges A| * q ^ 2) ^ m = (2 + boundary A * q ^ 2) ^ m`, completely eliminating the naive volume factor `(L ^ 2) ^ m` from the per-step operator cut-rank base! However, the global spectral ceiling `E_max = 3 * L ^ 2 * J` still requires polynomial degree `m = Θ(L ^ 2 * J / Δ)` for `O(1)` orthogonal contraction, and `(2 + boundary A * q ^ 2)` still grows polynomially in `boundary A` per step unless local terms away from `boundary A` are truncated/commuted via 2D detectability coarse-graining (Arad–Kitaev–Landau–Vazirani; Anshu–Arad–Vidick), combined with approximate (`δ > 0`) AGSP bootstrap overlap lower bounds and Fannes–Audenaert tail summation.

## 3. Build, Lint & Honesty Gate Verification

- `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Targets.GridAGSPLocalHamiltonian`:
  - `Build completed successfully (18324 jobs).` (`0` errors, `0` warnings)
  - `#print axioms` on `hasCutSchmidtRankLe_pow`, `richardson_boundary_isCutOperatorAGSP`, `grid_hamiltonian_richardson_isCutOperatorAGSP`, `bellDimer_parent_hamiltonian_agsp_control`, and `local_bellDimer_grid_agsp_control`: `[propext, Classical.choice, Quot.sound]`
- `bash scripts/dashboard-yaml-lint.sh --summary`:
  - `dashboard-yaml-lint: 629/629 valid, 0 errors, 49 warnings` (`0` errors and `0` warnings on `GridAGSPLocalHamiltonian.lean`)
- `plg_lib.validate_plg(plg_lib.parse_lean_plg(...))`:
  - `(True, [])` (valid `PLAIN` prose, `confidence: 78`, `breaks:` line, and `<svg viewBox="0 0 80 80">`)
- `bash scripts/check-imports.sh --gate`:
  - `imports GATE: green — 50 nuclear imports, at baseline.` (`2` targeted imports: `PhysProof.Targets.GridAGSP` and `PhysProof.Physics.Quantum.GridParentHamiltonian`)
- Honesty detectors on `PhysProof/Targets/GridAGSPLocalHamiltonian.lean`:
  - `python3 scripts/detect-conditional-form.py --gate` (and `--root PhysProof/Targets --json`): `0` hits on `GridAGSPLocalHamiltonian.lean`
  - `python3 scripts/detect-unused-hypothesis.py --root PhysProof/Targets --json`: `0` hits on `GridAGSPLocalHamiltonian.lean`
  - `python3 scripts/detect-exfalso-vacuous.py --root PhysProof/Targets --json`: `0` hits on `GridAGSPLocalHamiltonian.lean`
  - `python3 scripts/detect-vacuous.py --root PhysProof/Targets --json`: `0` hits on `GridAGSPLocalHamiltonian.lean`

## 4. Integrator Handoff Request

- Integrate after predecessor `gemini-grid-agsp-area-law-2026-11-12` (`62c0da52fec073d28262484f9af8ef3b15417879`).
- Add `import PhysProof.Targets.GridAGSPLocalHamiltonian` to `PhysProof.lean` and regenerate canonical derived stores (`.sorry-db`, `.proposals.json`, `heartbeats.md`, canonical reports, `.roads.json`) in the integrator checkout.
