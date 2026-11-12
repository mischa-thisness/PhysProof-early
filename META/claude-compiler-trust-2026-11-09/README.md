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
    unless the declaration rests on exactly N axioms of the generated native-evaluation shape and
    on no other non-standard axiom.
    - The shape is the name `<decl>._native.<native_decide|decide|bv_decide>.ax_…`, with `<decl>`
      declared in the same module, and the type `@Eq Bool e Bool.true` with `e` closed.
    - It is a shape test, not provenance: Lean records none. A hand-written axiom of exactly this
      shape over a closed Boolean that is really `false` would still pass.
    - The count reads Lean's imported axiom tables, which can drop an axiom
      (leanprover/lean4#15226). The census's table-free cross-check audits those tables.
  - `FuelBoundedAgreeBF.lean` pins `gapDetectorBitmap_correct` and its three bitmap consequences
    at 17.
  - The module's prose said 23 in eight places (two in the dashboard block, two in the module
    documentation, three docstrings and one comment). The kernel measured 18 on 10-31 and 17 after this
    change: 2 in Computation, 1 in Native and 14 in ScanChecks
    ([native-breakdown-probe.lean.txt](native-breakdown-probe.lean.txt)). The pins first ran at 0 and
    failed with the measured value ([pin-measurement.txt](pin-measurement.txt)).
- **The classifiers use the same shape test.** Two sites matched the `native_decide` name
  component alone: `AxiomCooccurrence.isGeneratedNativeAxiom`, and the axiom filter inside
  `AxiomCarriers.carrierCensus`. That missed `decide +native`, which would have been filed as
  declared debt. It also exempted any hand-written axiom whose name carried the component.
  `AxiomCarriers.isGeneratedName` was already right, because `isInternalDetail` covers these names.
- **One count, from three counters.** The environment held 34 generated axioms before this change,
  and 32 after. The two detectors had reported 37 and 38.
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

## Review, and what it changed

An independent review of the first commit (two lenses, two skeptics per finding;
[adversarial-review.json](adversarial-review.json)) reproduced nine findings. All are fixed in the
second commit:

- **The pin took any `_native` name.** `axiom cheat._native.native_decide.ax_1_1 : False` passed
  `assert_native_axiom_count … = 1`, and so did an axiom added by `run_cmd addDecl`.
  - The pin now requires the generated shape: the name pattern, a declaring declaration in the same
    module, and the type `@Eq Bool e Bool.true`.
  - Both forged axioms are refused, and real `native_decide` and `decide +native` proofs still pin at 1
    ([forged-axiom-probe1.out.txt](forged-axiom-probe1.out.txt),
    [forged-axiom-probe2.out.txt](forged-axiom-probe2.out.txt)).
  - The limit is stated in the docstring: a hand-written axiom of exactly the generated shape over
    a false Boolean cannot be told apart.
- **The kernel-trust lexer lost code.** It read `/-/--` as two nested comment openers, which blanked
  `Validation/VericodingTest.lean` from line 1804 to the end. It also opened a string at the char
  literal `'"'` and at raw strings.
  - It now follows Lean's own comment rule and knows char literals and raw strings.
  - A new fixture, `fraud_after_tricky_lexemes`, fails under the old lexer.
- **`compiler-trust-scan.py` blanked comments before strings.** A `--` or `/-` inside a string hid
  real uses.
  - It now takes its code view from the same single-pass lexer.
  - Its self-test asserts the exact lines counted, `[2, 9]`. The old blanking gives `[2, 5, 9]`.
- **Prose.**
  - Five places said the bitmap theorems carry "`assert_no_sorry` only". They now also name the pin.
  - The pin's comment and this README say it reads imported axiom tables (lean4#15226).
  - The file headers that still said 25 and ~47 sites give the current counts.
  - This README's own claims about `isGeneratedName` and the "34 to 32" count are corrected above.

Not changed: `scripts/proof-declaration-audit.py:37` still classifies generated axioms by the
`native_decide` component. It is outside this task's claim, the skeptics judged it out of this
commit's scope, and it errs on the conservative side (a `decide +native` axiom would be filed as a
declared axiom).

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
- The environment's generated-axiom count moves from 34 to 32. The detectors move from 37 and
  38 to 32, and the census's per-declaration counts change wherever these two axioms appeared.
