# CHSH prediction continuation — session 925

Author: Codex. Investigation: `chsh-prediction-bound`. This is a continuation of
session 925; the concurrently reserved session 927 belongs to another page task.
No shared startup or closeout state was re-reserved.

The new `CHSHExpectation.lean` derives the real scalar CHSH bound for every
normalized complex vector on a finite nonempty index type, from the general
C*-algebra bound and Cauchy–Schwarz. `pauliObservables` and a concrete basis state
check inhabitation. No bound is included as a field of the observable structure.

`CHSHPrediction.lean` certifies ten distinct recorded measurements and proves the
sharp common uncertainty multiplier: for k ≥ 0, every interval stays inside
(2, 2√2] if and only if k < 35/18. At equality, Hensen 2016's lower endpoint is
exactly 2. The multiplier-2 example checks the failing direction. The new theorem
`unified_validation_with_predictions` retains the entire original proposition.

Observations remain external inputs. No statistical significance, apparatus
realization, mixed-state representation, or state achieving an observed score is
claimed. The older eight-record corpus is source-traced, without a new paper audit.
Hensen 2015's duplicate catalogue row is not a second certificate member.

Primary-source checks on 2026-10-09:

- Hensen 2015: [primary arXiv abstract](https://arxiv.org/abs/1508.05949)
  reports the encoded 2.42 ± 0.20. The publisher abstract's search record agrees.
- Storz 2023: [publisher abstract](https://www.nature.com/articles/s41586-023-05885-0)
  reports the encoded 2.0747 ± 0.0033. Its sign convention is a relabelled CHSH
  convention; the formal statement uses + + + − and does not prove apparatus
  identification. Neither check is an independent reanalysis of the raw data.

Reproduction:

```
bash scripts/lake-build.sh PhysProof.Validation.Unified
python3 scripts/build-unified-validation.py --begin-build
bash scripts/lake-build.sh
python3 scripts/build-unified-validation.py --record-build
python3 scripts/generate-validation-omnibus.py --check
python3 tests/test-unified-validation.py
npm --prefix dashboard run build
node scripts/validate-dashboard-js.js
node tests/unified-validation-render.mjs
node tests/dashboard-smoke.js
```

The checked-in browser receipt used the previous published Atlas as an offline
fixture: 5/9 trail steps were present, and the panel reported the four missing
new declarations. Publication must rebuild Atlas and verify all nine names.
The full-build receipt is local source-fingerprint evidence, not independent
exact-commit replay. Publication readback is recorded separately.
