# Unified validation — session 925

Author: Codex. User scope: create the single-proof project, make it visible in the
Atlas, and give it a dedicated dashboard.

`PhysProof/Validation/Unified.lean` supplies `PhysProof.unified_validation`, a closed
conjunction of the generated prediction, refutation and band registries, followed
by the existing CHSH corpus theorem with its classical bound and exact Pauli
operator norm. This is assembly of existing mathematics. It does not derive every
registered band from physical principles or derive measured outcomes.

`/validation` is the specialty dashboard. `/atlas?validation=all` opens its companion
trail panel; a row-specific link uses the catalogue's stable row ID. Both read the
same build-time `/api/unified-validation` snapshot. The constellation groups rows
by domain. Atlas routes locate exact declarations; their dashed links are an
authored reading guide, not compiler dependency edges. Missing nodes are counted
and their source links remain available.

The catalogue is generated from current Lean annotations and the existing omnibus
scanner. Joins use source file and measurement name. Parameterized declarations
shared by multiple rows are not automatically credited. Benchmark flags, registered
formal comparisons, authored derivation review, and local compilation are distinct
fields. `_matches_derived` names in the same file are review leads only. A missing
review is an unknown, not a proof that the claim cannot be derived.

`data/validation-trails.json` records the first reviewed family: eight CHSH rows.
It identifies the source author, date, exact source hashes, hypotheses, external
observations and review limits. Changed source hashes demote the review. This is
source inspection, not an independent audit of the cited experimental papers.

## Validation

All Lean commands run through the repository wrapper. The full local build passed
8,928 jobs, including the new theorem's `assert_no_sorry` and `assert_pure_kernel`
guards and its concrete Ansmann projection. `build.json` binds the local full-build
result to the Lean source fingerprint and a log excerpt. It does not attest an
independent replay, public bootstrap, or deployment.

```sh
python3 scripts/build-unified-validation.py --begin-build
bash scripts/lake-build.sh
python3 scripts/build-unified-validation.py --record-build
python3 scripts/build-unified-validation.py --check
python3 scripts/generate-validation-omnibus.py --check
python3 tests/test-unified-validation.py
cd dashboard && npm run build
# From repository root:
node scripts/validate-dashboard-js.js
node tests/dashboard-smoke.js
node tests/unified-validation-render.mjs
```

The Python tests cover cross-file name collisions, shared parameterized formulas,
stale reviews and evidence-layer invariants. The browser tests use the bundled
Worker and cover catalogue counts, filtering, selection links, phone/landscape
layout, Atlas trails, keyboard close, absent WebGL, failed fetch and retry controls.
`UV_ATLAS_DATA` can select a local Atlas fixture; `UV_RENDER_OUT` selects the render
directory. A fixture's existence is not a current-source Atlas receipt. Publication
must pass the normal fresh-source Atlas deployment gate.

No measurement, uncertainty, declared band or existing theorem type was changed.
The universal derivation objective and the unregistered benchmark rows remain
visible work, not newly claimed scientific results.

## Publication readback

`publication.json` records the live catalogue fingerprint, source-viewer retrieval,
Atlas hash and six-of-six trail resolution. `current-atlas-checks.json` records the
full focused browser suite on the refreshed Atlas. The initial `browser-checks.json`
used the older fixture and honestly reported five of six located nodes. These
observations are retained separately.
