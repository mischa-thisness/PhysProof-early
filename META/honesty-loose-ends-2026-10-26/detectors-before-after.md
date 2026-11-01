# Honesty detectors before and after this branch's docstring edits

Base: `origin/main` `f3f5a99fc` (Lean 4.36.0-rc2). Edited: the same tree with this branch's 50 Lean files and `docs/RIGOR-DETECTORS.md` (branch commit `34c1849cf`). Both were private reflink copies; the detector scripts ran unmodified (main did not change them since `ba5f0cd1e`).

## `detect-conditional-form.py --gate --summary` (base)
```
SUMMARY: 24 conditional-form, 4 tautological / 22779 total theorems
WARNING: 21 theorems counted as 'done' are conditional-form (0 undisclosed, 1 allowlisted, 20 self-annotated)
Report: .conditional-form-report.json
cf-gate exit 0
```
## `detect-conditional-form.py --gate --summary` (edited)
```
SUMMARY: 24 conditional-form, 4 tautological / 22779 total theorems
WARNING: 21 theorems counted as 'done' are conditional-form (0 undisclosed, 1 allowlisted, 20 self-annotated)
Report: .conditional-form-report.json
cf-gate exit 0
```

## Findings compared with line numbers ignored
```
.conditional-form-report.json : same findings
.axiom-discharge-report.json : same findings
.exfalso-vacuous-report.json : same findings
.unused-hypothesis-report.json : same finding names
   rt_subadditivity {'self_annotated': (False, True)}
   computable_physics_complete_bridge {'self_annotated': (False, True)}
```

The two unused-hypothesis changes are intended: the new docstrings of `rt_subadditivity` and `computable_physics_complete_bridge` disclose the unused hypotheses, so the detector now reads them as self-annotated.

## Other checks

- `classify-proof-kind.py --no-write`: identical output on base and edited trees, so no proof-kind count moves.
- `test-honesty-detectors.py`: exit 0 on both trees.

The same comparison at the old base `ba5f0cd1e` (Lean 4.30, 2026-10-26) gave the same result.
