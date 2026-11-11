# Compiler-trust housekeeping: evidence, 2026-11-09

Item 6 of the [honesty and validation menu](../claude-project/honesty-validation-lean436-2026-11-01.md),
done on Mischa's instruction of 2026-11-09 ("do what is best for the rest of the menu").
It is stacked on the guard-the-guards branch (item 1) and was built on Lean 4.36.0-rc2.

## What changed

- **Two proofs move from `native_decide` to `decide +kernel`.**
  - `phase6_output_verified` (`GapCorrectnessStructureNative`) and `phase6_on_scanResult_verified`
    (`GapCorrectnessStructureScanChecks`) are converted.
  - Both docstrings called the compiled run "kernel-checked". That was false until now.
  - The kernel closes both in about a second, including the import
    ([decide-kernel-probe.lean.txt](decide-kernel-probe.lean.txt), run against the main build).
  - Each file's banner now states its live count: 7 sites remain in Native and 18 in ScanChecks,
    against the "All 12" and "All 23" written at session 787.
- **A build-checked trust grade.**
  - `PhysProof/Util/AssertNativeCount.lean` adds `assert_native_axiom_count decl = N`. The build fails
    unless the declaration rests on exactly N generated native-evaluation axioms (any `_native`
    name component) and on no other non-standard axiom.
  - `FuelBoundedAgreeBF.lean` pins `gapDetectorBitmap_correct` and its three bitmap consequences
    at 17.
  - The module's prose said 23 in five places. The kernel measured 18 on 10-31 and 17 after this
    change: 2 in Computation, 1 in Native and 14 in ScanChecks
    ([native-breakdown-probe.lean.txt](native-breakdown-probe.lean.txt)). The pins first ran at 0 and
    failed with the measured value ([pin-measurement.txt](pin-measurement.txt)).
- **The classifiers key on `_native`.** `AxiomCarriers.isGeneratedName` and
  `AxiomCooccurrence.isGeneratedNativeAxiom` matched the `native_decide` component only. They would
  have filed a `decide +native` or `bv_decide` axiom as declared debt.
- **One count, from three counters.**
  - `detect-kernel-trust-extension.py` counted three `Name` literals (``` `native_decide ```) as
    tactic uses, giving 37.
  - `compiler-trust-scan.py` counted those and a string literal, giving 38.
  - Both now give 32, matching the 32 generated axioms the census finds in the environment
    ([census-on-this-tree.txt](census-on-this-tree.txt): 0 mismatches over 69,734 declarations).
  - Each detector has new fixtures. The kernel-trust self-test gains its first `decide +native`
    positive case and a "must not even be an escape site" list. The compiler-trust self-test gains a
    native-count assertion.
  - Reverting either detector's pattern to the old one fails its self-test, so the fixtures are
    load-bearing.
- `docs/AXIOM-LEDGER.md` §3 gains a dated update with the remaining 32 sites by file.

## Checks

- `lake build` of the whole project passes: 20,719 jobs ([full-build-tail.txt](full-build-tail.txt)).
- `make conditional-form`, `make axiom-discharge`, `make exfalso` and `make unused-hyp` show no
  change in the touched files.
- `make kernel-trust-gate` passes, and both detector self-tests pass.

## Not changed, on purpose

- `Papers/stochastic-superoptimization/claim-audit.json` still quotes "23 native_decide sites". It is a
  dated snapshot of the source at its `dependency_commit` (2026-10-13), and its `source_sha256`
  pins the files it quotes. Editing the quotation would falsify the record. The paper's next
  claim audit should re-quote.
- `dashboard/src/data/openai-math.json` quotes "38 native_decide uses" inside a dated 2026-10-06
  review record. It stays as written.

## For the integrator

- Please add `import PhysProof.Util.AssertNativeCount` to `PhysProof.lean`. The file is
  integrator-owned. The module is already reachable through `FuelBoundedAgreeBF`, so
  `orphan-check` passes without it.
- The public escape-site count moves from 34 to 32.
