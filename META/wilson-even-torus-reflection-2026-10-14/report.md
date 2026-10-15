# General Even-Torus Wilson Reflection Positivity & Road Reconciliation (`wilson-even-reflection-2026-10-14`)

## Scope and Objective

This workstream delivers Pillar 3 of the lead-seat execution plan:

1. **Constructive YM Layer 12 — General Even-Torus Reflection Positivity (`PhysProof/Physics/QFT/Constructive/WilsonEvenTorusReflection.lean`, 872 lines):**
   Lifts the site-reflection link/plaquette tripartition, product Haar disintegration, and scalar reflection positivity from `d = 4, L = 4` (`WilsonReflectionPositivity.lean`) to **arbitrary spacetime dimension `d` and arbitrary even torus side length `L = 2 * m` (`[NeZero m]`)**, and proves the **odd-torus (`L = 2 * m + 1`) antipodal normal-link self-reflection obstruction**.
2. **Road Reconciliation (`.roads.json`, `road-2026-10-13-001`):**
   Reconciles `road-2026-10-13-001` with landed repository truth by marking Stage A (`U0-rectangle-audit`, `A1-reflection-map`, `A2-site-RP`, `A3-pairing-identities`, `A4-box-and-strips`) and Stage B (`B1-link-RP`) as `"landed"` (`"landed_session": 954`) with exact module and commit citations, and appending Stage C (`C0-even-torus-site-RP` landed with `WilsonEvenTorusReflection.lean`, `C1-even-torus-link-RP` and `C2-even-torus-rectangle-tower` open).

## Mathematical and Kernel Summary

1. **Modular Reflection Arithmetic on `ZMod (2 * m)` (`[NeZero m]`):**
   - `val_neg_even`: explicit value of `(-z).val` on `ZMod (2 * m)` (`0` when `z = 0`, `2 * m - z.val` when `z ≠ 0`).
   - `val_neg_sub_one_even`: for every `z : ZMod (2 * m)`, `(-z - 1).val = 2 * m - 1 - z.val`.
   - `val_add_one_of_lt_half`: for `z.val < m`, `(z + 1).val = z.val + 1`.
   - `reflectSite_fixed_even_iff`: `reflectSite ν x = x ↔ (x ν).val = 0 ∨ (x ν).val = m`.

2. **General Even-Torus Link and Plaquette Tripartition (`Edge d (2 * m)` and `TorusPlaq d (2 * m)`):**
   - `BoundaryEven m ν`, `PositiveEven m ν`, `ClosedPositiveEven m ν`, `closedPositiveEven_iff`.
   - `reflectEdge_boundary_even`, `boundaryEven_not_positiveEven`, `positiveEven_reflect_iff`, `link_partition_even`, `splitEdgeEquiv_even`.
   - `BoundaryPlaqEven m ν`, `PositivePlaqEven m ν`, `positivePlaqEven_reflect_iff`, `boundaryPlaqEven_support`, `positivePlaqEven_support`.
   - `wilsonAction_split_even`: decomposes `wilsonGibbsAction (torusPlaquettes d (2 * m)) U` into `boundaryActionEven m ν U + positiveActionEven m ν U + positiveActionEven m ν (reflectConfig ν U)` with no plaquettes crossing between the two open halves.

3. **General Even-Torus Haar Disintegration and Scalar Reflection Positivity:**
   - `splitConfigEquiv_even` and `measurePreserving_splitConfig_even`: product Haar measure on `ConfigSpace N (Edge d (2 * m))` disintegrates into boundary Haar and two independent identical positive-half Haar measures.
   - `scalar_reflection_positive_even`: for any `N, d, m` (`[NeZero m]`), `ν : Fin d`, `β : ℝ`, and bounded measurable `F : ConfigSpace N (Edge d (2 * m)) → ℝ` with `DependsOn F (ClosedPositiveEven m ν)`,
     $$0 \le \int F(U)\, F(\Theta_\nu U)\, d\mu^{\mathrm{Wilson}}_{d, 2m, \beta}(U).$$
   - `linkTraceEven` and `linkTraceEven_reflected_nonneg`: nonconstant $SU(2)$ closed-half observable on any even torus, instantiated on the 4D `L = 6` (`m = 3`) torus.
   - `boundaryEven_two_iff`, `positiveEven_two_iff`, `closedPositiveEven_two_eq`: exact compatibility with `L = 4` (`m = 2`) in `WilsonReflectionPositivity.lean`.

4. **Odd-Torus (`L = 2 * m + 1`) Antipodal Normal-Link Obstruction:**
   - `neg_sub_one_half_odd`: `-(m : ZMod (2 * m + 1)) - 1 = (m : ZMod (2 * m + 1))`.
   - `reflectEdge_antipodalNormalEdgeOdd` and `reflectConfig_antipodalNormalEdgeOdd`: on `Edge d (2 * m + 1)`, `reflectEdge ν` fixes the antipodal normal link `(antipodalSiteOdd d m, ν)` as a stored link label while `reflectConfig ν` inverts its gauge group variable.
   - `no_disjoint_normal_link_partition_odd`: no tangential boundary predicate and open positive-half predicate on `Edge d (2 * m + 1)` can satisfy `Pos (reflectEdge ν e) ↔ ¬ Bdry e ∧ ¬ Pos e` for all links.

## Verification

- `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonEvenTorusReflection` — exited `0` (3384 jobs, 0 warnings, 0 errors, 8 `assert_no_sorry` and 19 `assert_pure_kernel` guards).
- `python3 scripts/road.py validate && python3 scripts/road.py --self-test` — exited `0` (`valid`, all fixtures pass).
