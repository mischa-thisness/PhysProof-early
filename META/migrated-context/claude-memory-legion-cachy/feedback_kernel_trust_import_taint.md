---
name: kernel-trust-import-taint
description: Importing Util.AxiomCarriers or Util.AssertNativeCount into a library module tags it and every dependent "compiler-trusted" in the public kernel-trust report; run the detector in every integration gate set
metadata:
  type: feedback
---

`scripts/detect-kernel-trust-extension.py` tags a module "compiler-trusted" when it can reach an escape site by imports. `PhysProof/Util/AssertNativeCount.lean` is one (a `bv_decide` Name literal the scanner matches), and `Util/AxiomCarriers.lean` imports it. So any library module that imports either one (to use `assert_axiom_retired`, `assert_axiom_carriers_confined`, `assert_native_axiom_count`) drags all its dependents from kernel-pure to compiler-trusted-transitive in `.kernel-trust-report.json`, which feeds the public atlas.

Seen twice on 2026-11-13 in Gemini branches: `MathLibDebt -> AssertNativeCount` (124 modules, 93.1% -> 83.4%) and `ScalarField -> AxiomCarriers` (76 modules, 93.1% -> 87.1%).

**Why:** my integration gate script did not run this detector, so the second one passed 32 green gates and was caught only because I printed the report's stats in the summary and noticed they came from a stale committed store.

**How to apply:** keep those asserts in the root `PhysProof.lean` (where `assert_axiom_retired` belongs anyway: in a leaf it can pass vacuously). Run `python3 scripts/detect-kernel-trust-extension.py` after `export-module-import-graph.py` in every integration round and compare `module_tier_counts` with main's fresh report, not with a committed store. Related: [[gate_blind_spot_is_its_imports]], [[detector_reads_cached_census]].
