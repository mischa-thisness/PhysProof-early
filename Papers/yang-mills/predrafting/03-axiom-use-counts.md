# §7 Axiom Use-Count Audit

**Pre-drafting task #3 for the Yang-Mills pillar paper.**
Generated session 445, HEAD.

## Methodology

1. Source-of-truth definition of "YM-pillar scope":
   `docs/pillar-criteria.json` → `pillars["yang-mills"]["scope_paths"]`.
2. Enumerated all `axiom <name>` declarations across `PhysProof/` (136 raw matches;
   50 declarations land inside the YM scope_paths).
3. For each candidate axiom (the YM-scope declared axioms plus every entry in
   `mathlibDebtItems` registered in `PhysProof/Axioms/MathLibDebt.lean`),
   ran word-bounded grep `grep -rn -w '<name>' PhysProof/ --include='*.lean'`
   and split the hits into TOTAL (any file) and YM-USE (YM-scope file only).
4. Top-10 ranking is **by YM-use count**, because that is what §7 of the paper
   needs (the spotlight is for axioms most-used inside the YM pillar). When ties,
   total-count breaks them.
5. Cross-referenced with `PhysProof/Axioms/MathLibDebt.lean` for retirement plans
   and `docs/YANG-MILLS-CONSTRUCTION.md` for charter layer positions.

## Top-10 ranking

| Rank | Axiom | YM-use | Total | File | LOC | Layer | Bibliographic ref | Retirement plan |
|------|-------|--------|-------|------|-----|-------|-------------------|-----------------|
| 1 | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | 17 | 18 | `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1716` | 4 | 11 | Osterwalder & Schrader 1973/75 + Glimm-Jaffe Ch. 6-7 + Nelson 1973 | `PhysProof/Foundations/QFT/OS/Reconstruction.lean` EXTEND, +~900 LOC, Layer 11 (the headline Layer 11 build piece) |
| 2 | `wightman_reconstruction_antiunitary_axiom` | 13 | 14 | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1206` | 6 | 9 | Streater-Wightman §3-4 (Wightman reconstruction theorem) | `PhysProof/Foundations/QFT/Wightman/Reconstruction.lean` NEW, ~800 LOC, Layer 9 |
| 3 | `borchers_wightman_hk_net` | 12 | 13 | `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:719` | 3 | 9→11 bridge | Borchers 1962 | `PhysProof/Foundations/QFT/HaagKastler/BorchersConstruction.lean` NEW, ~700 LOC, Layer 9-bridge-to-11 (data side: net constructor) |
| 4 | `cubitt_perez_wolf_encoding` | 11 | 12 | `PhysProof/Targets/SpectralGapUndecidability.lean:709` | 2 | 12 + 8-bridge | Cubitt-Perez-Garcia-Wolf 2015 (arXiv:1502.04573, 146 pp.) | `PhysProof/Foundations/ItFromBit/CubittPerezWolf.lean` NEW, ~3,000-5,000 LOC, Layer 12. Realistic horizon: 6-12 months |
| 5 | `borchers_wightman_hk_gap_transfer` | 8 | 9 | `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:792` | 4 | 9→11 bridge | Borchers 1962 + Haag duality | Same target file as #3, +the properties-side proof (Haag duality + locality + mass-gap transfer). Co-retires with #3. |
| 6 | `margolus_levitin_action_lower_bound_axiom` | 7 | 10 | `PhysProof/Axioms/MathLibDebt.lean:1310` | 2 | 1 + 4 | Margolus-Levitin 1998 (Physica D 120) | `PhysProof/Analysis/UnboundedOperator/MargolusLevitin.lean` EXTEND, +~80 LOC, Layer 1+4 (dimensional inequality from spectral bound). |
| 7 | `wightman_forward_tube_analyticity_axiom` | 7 | 8 | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:717` | 5 | 2 | Streater-Wightman §3-3 + Bogolubov-Logunov-Oksak-Todorov §10.4 | `PhysProof/Analysis/Distribution/HolomorphyOnTube.lean` NEW, ~600 LOC, Layer 2 + `Foundations/QFT/Wightman/SpectralCondition.lean` EXTEND |
| 8 | `mathlib_debt_limit_kernel_weak_star` | 7 | 8 | `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:848` | 15 | 3 | Banach-Alaoglu weak-\* (Reed-Simon Vol. I §IV.5; Bogachev Vol. II §6) | `PhysProof/Analysis/Measure/WeightedBanachAlaoglu.lean` NEW, ~250 LOC, Layer 3 (weighted-norm Banach-Alaoglu specialization). |
| 9 | `transferMatrix_spectral_square_root_exists` | 6 | 7 | `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:528` | 6 | 1 | Mercer's theorem + Reed-Simon VI.14 / VI.22 | `PhysProof/Analysis/HilbertSchmidt.lean` EXTEND, +~300 LOC, Layer 1 (compact-self-adjoint spectral sqrt). |
| 10 | `constructive_yang_mills_existence_axiom` | 5 | 11 | `PhysProof/Targets/YangMillsMassGap.lean:353` | 13 | 15 | Jaffe-Witten 2000 Clay statement + Balaban 1984-89 + Magnen-Rivasseau-Seneor 1993 | `PhysProof/Targets/YangMillsExistenceMassGap.lean` EXTEND, +~600 LOC, Layer 15. The Clay Prize integration point. Retirement IS §8 of the paper. |

## `weighted_stepFun_L2_convergence` verification

**Pinned use-count: 14 (word-bounded), 0 in YM-pillar scope.**

```
$ grep -rn -w 'weighted_stepFun_L2_convergence' PhysProof/ --include='*.lean' | wc -l
14
```

Of those 14 mentions:
- 1 axiom declaration (`PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:1858`)
- 1 actual call-site (`PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:2149`:
  `weighted_stepFun_L2_convergence E f C hC hf hf_meas N y hy`)
- 1 `assert_no_sorry` reference (line 3802)
- 11 docstring / comment mentions within `PhysProof/Analysis/UnboundedOperator/` and 1 in `PhysProof/Axioms/MathLibDebt.lean`

**The ×11 figure in Chapter Plan §7 is incorrect on two counts:**

1. **Number wrong.** Word-bounded total mentions = 14, not 11. If "×11" was
   meant to subtract decl + assert_no_sorry + the continuous-variant docstring,
   the arithmetic still doesn't land on 11 — and grep without the
   `_continuous` exclusion gives 15 mentions.
2. **Scope wrong.** The axiom lives in `PhysProof/Analysis/UnboundedOperator/`,
   which is NOT in `pillar-criteria.json` → `yang-mills.scope_paths`. Per the
   project's source-of-truth (`scripts/release-audit.py --pillar yang-mills`),
   `weighted_stepFun_L2_convergence` is not a YM-pillar axiom; it is a
   spectral-theory infrastructure axiom that YM downstream consumes
   transitively via `Analysis/UnboundedOperator/SpectralTheorem.lean`.

The §7 lead-axiom should be **`os_reconstruction_with_mass_gap_and_nontriviality_axiom` (17 YM-uses, 18 total)** — this is the actual most-consumed mathlib-debt axiom inside the YM pillar at HEAD.

## Total YM-pillar axiom count at HEAD

**50 axioms declared in YM scope_paths**, not 31.

The Chapter Plan §7 figure of "31 mathlib-debt axioms" refers to the
`mathlibDebtItems` registry in `PhysProof/Axioms/MathLibDebt.lean`, which lists
28 named registry entries (a few parse artifacts inflate to 34 in raw extraction).
Those entries name axioms that may or may not be declared inside YM-scope files;
many are declared in `Foundations/ComputableAnalysis/`, `Geometry/FiberBundle/`,
or `Algebra/LieGroup/` and are NOT scope_path matches for the YM pillar.

The discrepancy:
- **50** axioms declared inside YM scope_paths (the strict pillar-criteria definition).
- **28** named items in `mathlibDebtItems` registry (the "in-house build queue").
- **15** of the 50 YM-scope axioms appear in the `mathlibDebtItems` registry.
- The remaining 35 YM-scope axioms are mostly `*Holds.placeholder` entries from
  the `Foundations/Pregeometry/` family — these are tagged `frontier-research`
  (in `frontierResearchItems`), not `mathlib-debt`.

**§7 needs to choose its scope explicitly:**
- (A) "31 in-house build-queue axioms registered for the YM pillar" — does not
  match either headcount cleanly. The closest match is the 15 mathlib-debt-tagged
  axioms inside YM scope_paths + the 15 mathlib-debt axioms downstream of YM
  via Analysis/UnboundedOperator + Geometry/FiberBundle + Algebra/LieGroup (the
  spectral / geometric / Lie-algebraic infrastructure).
- (B) "50 axioms declared in YM scope_paths" — the strict honest count.
- (C) "28 mathlib-debt items in the registry" — the cross-pillar in-house
  build queue, broader than just YM.

Recommendation: pick **(C) "28 in-house build-queue items"** and treat (B)
as a secondary statistic. The top-10 above lists axioms relevant to YM by
use-count; the remaining 21 from (C) follow below.

## Remaining 21 (compact table; mathlib-debt registry, not in top-10)

| Axiom | YM-use | Total | File | Layer |
|-------|--------|-------|------|-------|
| `cubitt_perez_wolf_encoding_computable` | 4 | 5 | `PhysProof/Targets/SpectralGapUndecidability.lean:732` | 12 + 8 bridge |
| `cubitt_perez_wolf_encoding_halting` | 4 | 5 | `PhysProof/Targets/SpectralGapUndecidability.lean:772` | 12 + 8 bridge |
| `mathlib_debt_limit_cluster_decomposition` | 3 | 3 | `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1086` | 3 |
| `mathlib_debt_limit_temperedness` | 3 | 3 | `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1128` | 3 |
| `stones_theorem_bijection_nontrivial_axiom` | 2 | 12 | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2194` | 1 |
| `hermitian_eigenvalues₀_continuous` | 0 | 35 | `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:173` | 1 |
| `weighted_stepFun_L2_convergence` | 0 | 14 | `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:1858` | 1 |
| `berry_keating_operator_existence_axiom` | 0 | 13 | `PhysProof/Targets/RiemannHypothesis.lean:365` | 1 + 15 |
| `multivariate_continuous_to_shallow_relu_uat_axiom` | 0 | 11 | `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:632` | 3 + 4 |
| `horizontalLift_ode_existence` | 0 | 11 | `PhysProof/Geometry/FiberBundle/Connection.lean:1079` | 7 |
| `LieAlgValued1FormIsSmooth.placeholder` | 0 | 8 | `PhysProof/Geometry/FiberBundle/Connection.lean:162` | 7 |
| `LieAlgValued2FormIsSmooth.placeholder` | 0 | 8 | `PhysProof/Geometry/FiberBundle/Curvature.lean:264` | 7 |
| `clebschGordan_equivariant_iso_inhabited_axiom` | 0 | 6 | `PhysProof/Algebra/LieGroup/SU2Irreps.lean:333` | 6 |
| `adjointFieldMap_exists_axiom` | 0 | 6 | `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:237` | 2 |
| `horizontalLift_ode_uniqueness` | 0 | 5 | `PhysProof/Geometry/FiberBundle/Connection.lean:1303` | 7 |
| `LieGroupRepIsSmooth.placeholder` | 0 | 5 | `PhysProof/Algebra/LieGroup/Representations.lean:191` | 6 |
| `courant_fischer_intermediate_k_axiom` | 0 | 5 | `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:838` | 1 |
| `nelson_analytic_vector_ess_self_adjoint_axiom` | 0 | 4 | `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:215` | 1 |
| `relu_discriminatory_axiom` | 0 | 3 | `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:154` | 4 bridge |
| `SymmetricPower_normedAddCommGroup_innerProductSpace` | 0 | 1 | (registry-only, no live decl; s328-329 retired the instance via `HilbertSymmetricPower` wrapper) | 8 |
| `ExteriorPower_normedAddCommGroup_innerProductSpace` | 0 | 1 | (registry-only, no live decl; s328-329 retired via `HilbertExteriorPower`) | 8 |

Recently retired (no longer alive at HEAD):
- `pathVelocity_coords` — retired s398 to `noncomputable def pathVelocity_coords` at `PhysProof/Geometry/FiberBundle/Connection.lean:764`.
- `pathVelocity_const_coords` — retired to `theorem` at `Connection.lean:629`.
- `symMap_descent_injective` — retired s333 to theorem (Mathlib/SymMapDescent.lean).
- `antiExtLift_injective` — retired s333.
- `bargmann_hall_wightman_extension_axiom` — retired s346 iter 7.
- `jost_point_total_reflection_axiom` — retired s346 iter 5.

## Anomalies

1. **The `×11` lead-claim is wrong** (see verification section above).
   Recommendation: rewrite the §7 lead to reference
   `os_reconstruction_with_mass_gap_and_nontriviality_axiom (×17 YM-uses)` —
   it is the actual #1 by every honest measure (YM-use, total-use, charter
   centrality at Layer 11).
2. **Scope ambiguity.** The Chapter Plan's "31 mathlib-debt axioms" does not
   match any clean headcount at HEAD. §7 needs to pick its scope explicitly
   (see "Total YM-pillar axiom count" above) and add a methodology paragraph
   ("axiom in scope ⇔ declared in `pillar-criteria.json` → `yang-mills.scope_paths`
   OR registered in `PhysProof.Axioms.mathlibDebtItems` consumed transitively
   by a YM-scope theorem"). Without this, the table headers are ambiguous.
3. **`hermitian_eigenvalues₀_continuous` is the heaviest by total use (35)**
   but has zero YM-pillar uses — its downstream is the It-from-Bit /
   neural-gap-detection family. If §7 wants a "most-used in the whole
   library" framing (not "most-used in YM"), this is the #1 candidate.
4. **The "31 → 50" gap is mostly Pregeometry frontier-research items.** Of
   the 50 axioms declared inside YM scope_paths, 35 are `*Holds.placeholder`
   classified as `frontier-research` (`PhysProof.Axioms.frontierResearchItems`),
   not as `mathlib-debt`. They will not retire when Mathlib catches up; they
   wait on the underlying physics being formalized. §7 should call this out
   if it lists them, because the "retirement plan" framing doesn't apply.
5. **Three top-10 axioms (#1, #2, #3+#5) co-retire as a single Layer-9-to-11
   bridge.** OS reconstruction + Wightman reconstruction + Borchers
   construction together represent the dominant single Layer-11 work item
   (~2400 LOC aggregate). The §7 spotlights could be reordered to surface
   this dependency: "three axioms, one Layer 11 build."
6. **`constructive_yang_mills_existence_axiom` only has 5 YM-pillar uses**
   despite being THE Clay axiom. This is consistent with §8's scope-out
   framing — the axiom is structurally isolated by design (only consumed by
   capstone wrappers + the unconditional companion).
7. **`adjointFieldMap_exists_axiom`** lives in `Analysis/Distribution/` (not
   YM-scope) but is consumed by Wightman tower content downstream. If §7
   spotlights infrastructure consumed by but not declared in YM-scope, this
   would join the list.
8. **`berry_keating_operator_existence_axiom` (13 total uses, 0 YM)** is the
   Riemann-pillar headline axiom; it sits in `PhysProof/Targets/RiemannHypothesis.lean`
   and is a peer to `constructive_yang_mills_existence_axiom`. Listed here
   for cross-pillar visibility.
