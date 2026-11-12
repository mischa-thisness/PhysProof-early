# Expr-level honesty scan, report-only: evidence, 2026-11-09

This is item 3 of the [honesty and validation menu](../claude-project/honesty-validation-lean436-2026-11-01.md),
done on Mischa's instruction of 2026-11-09 ("do what is best for the rest of the menu"). It is a
**report**: it gates nothing, changes no count and edits no ledger. Feeding its findings into
`classify-proof-kind` would change public counts, and that decision belongs to Mischa.

## What landed

- `scripts/ExprHonesty.lean` is the scanner. It is the v8 source rebuilt on 2026-11-01, whose
  sha256 begins `40b244166ca10fdc`, with two changes:
  - A conditional-form or statement check that runs out of budget or throws is now emitted as
    `CF_UNKNOWN` or `STMT_UNKNOWN`. It used to return "not flagged".
  - Every control character in a name or module is escaped in the JSON it writes.
- `scripts/expr-honesty-scan.py` compiles the scanner to its own olean, under `.lake/`, and runs it.
  - `--self-test` runs the frozen holdout `tests/expr-honesty/Holdout.lean` against the labels in
    `labels.json` and compares with the pinned `expected.json`.
  - `--live --output F` scans every Prop-typed `PhysProof` declaration and writes a report.
  - The report joins the hits with `.sorry-db` and with `PLACEHOLDER_TRIVIAL` markers that sit
    directly above a declaration.
- `tests/test-expr-honesty.py` covers the row reader, the strict and weak tiers, and the
  placeholder join, offline.

## Measured

**Holdout** (`--self-test`, 4 s). The labels were frozen before the scanner's first run on them.
On 2026-11-09 the scan gave:

| | Caught | False alarms |
|---|---|---|
| Conditional form, strict tiers | 15 of 24 | 1 of 10 (`g09_modus_ponens`, binder order) |
| Conditional form, all tiers | 19 of 24 | 2 of 10 (adds `g05_proj_lemma`, a PROJ-tier control) |
| Exfalso vacuity | 10 of 12 | 0 of 9 |

- The 10-31 record said 14 of 24 and 1 of 9. One control (`g06_mixed_work`) failed to elaborate
  then, because the holdout lacked `import Mathlib.Tactic.NormNum`. That import is added, so the
  controls number 10.
- The one-case difference in strict catches could not be reconstructed from the 10-31 transcript,
  and the figures above are today's.

**The unknown path can fail.** [self-test-mutants.json](self-test-mutants.json) records two planted
faults:
- With a budget of 1 for both checks, the self-test fails and reports 24 unknowns.
- With the old behaviour planted (timeouts swallowed), the same budget gives 0 unknowns. The only
  sign is that the catch counts drop.

**Live tree** ([live-report-2026-11-09.json](live-report-2026-11-09.json), 169 s):
- It found 26,969 Prop declarations, with 65 CF, 1 EXF and 37 STMT hits and 0 errors.
- 14 checks were **unknown**: 8 vacuity checks ran out of fuel, and 6 statement checks ran out of
  budget. The six statement checks are on `SU2.exists_unit_axis_angle_of_norm_eq_one`,
  `fullPlaquetteReading_pos`/`_neg`, `pvmRepresentsC_congr_pvm` and the two
  `GridQuantumState ... conjugate` lemmas. Before this change those six read as clean.
- Done-genuine declarations flagged by the proof-term scan:
  - `lattice_massGap_uniform`: CF REPACK and STMT-REPACK; its own docstring says its
    honest-count bucket remains conditional form.
  - `freeScalarField_massGap`: CF REPACK; its own comment says "Conditional form is retained".
  - `selfDual_is_yangMills`: STMT-DEFEQ-UNUSED. The conclusion holds by definitional unfolding
    without the stated hypothesis, consistent with its docstring ("NOT yet a genuine instanton
    theorem").
- Done-genuine declarations tagged `PLACEHOLDER_TRIVIAL` in their own docstrings, all in
  `Geometry/FiberBundle/Curvature.lean`:
  - `bianchi_identity_bundle`
  - `CurvatureForm.is_horizontal`
  - `yangMills_topological_bound`
  - `selfDual_is_yangMills`, the one the scan also flags.

Every one of these discloses itself in prose while the raw bucket says genuine. That is the
reason the menu proposed moving the first two to `specified` (item 3b). Doing so is a ledger
change in `.sorry-db`, an integrator-owned file, and is put to the integrator and Mischa, not done
here.

## Known limits

- Binder order makes modus ponens look like an eta-identity: `g09` in the holdout, and
  `bmv_witness_requires_locc` in the live tree.
- The scan does not see lemma forwarders, specialisation, kernel-decided vacuity, index
  unification, or laundering through a helper.
- The rules were written with the 2026-10-26 corpora in view, so only the holdout rows are honest
  estimates.
