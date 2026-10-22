"""Write this checkpoint's handoff only after all local evidence passes."""
from pathlib import Path
import json

m = Path(__file__).resolve().parent
d = json.loads((m / 'dashboard-validation.json').read_text())
b = json.loads((m / 'full-build01-result.json').read_text())
c = json.loads((m / 'axiom-census.json').read_text())
assert d['browser_pass'] and b['exit_code'] == 0
assert d['source_commit'] == b['revision'] == c['candidate_commit']
assert d['axiom_count'] == c['candidate_count'] == 116
assert len(c['removed']) == 8 and not c['added']
text = f'''# Eight axiom retirements: checked continuation

The fixed source **`{b['revision']}`** passes the full wrapper build with
**{b['jobs']} jobs**. Independent source census confirms **124 → 116 axioms**,
exactly eight removed and zero added. The actual generated dashboard passed
**{d['browser_assertions']} browser assertions**, including its visible count,
ledger, exact build receipt, Atlas classification, and source viewer.

This is a second checkpoint. The six-retirement source, build, reports, screenshots,
and submitted tip `e13ccd9bbe00d39ee5f18b277d2e6dbc9716afda` remain unchanged in the
parent directory. The later unitarity investigation is not counted here.

## Changes and mathematical scope

The original six replacements construct the G2 and Spin10 carriers, group laws,
and topologies. Their compact-simple property axioms remain. This continuation
also retires the exact original private names and signatures:

- `freeScalarField_poincareRep_mul_axiom`.
- `freeScalarField_poincareRep_domain_axiom`.

Actual mass-shell restrictions have dense complex span. The completed bosonic
Fock construction proves vacuum-word cyclicity, and more precisely that the
closure of words of length at most N equals the closed particle cutoff N.
Covariance preserves word length. Boundedness then extends preservation to each
completed cutoff, proving domain invariance. Covariance, vacuum invariance, and
the actual test-function action law identify multiplication on a dense span.
No unbounded field is applied to a full-space limit.

Both model theorems retain exactly the original representation data, covariance,
and vacuum-invariance assumptions, plus Lean's standard three axioms. Neither
uses unitarity or either retired assumption. The pure analytic support has only
the standard three axioms. The complete ScalarField constructor retains ten
model assumptions at this checkpoint, with no `sorryAx`.

## Fixed dependencies

The signed Scalar continuation `0c1e536b706ef7466442c56d4cb2d2b69e3ae0d9`
contains these fixed, independently reviewed helper submissions:

- Fock cyclicity/cutoffs: `550614612582d00b1581af2b438aff08ae0389d2`.
- Cyclic covariance: `9a20f9a200f440eb926530a84eb60ed46d7fd9d6`.
- Poincare action law: `bd0939c63d628c055e59ac91c8a812f82d866640`.

They were merged normally into the six-retirement validation branch. Their exact
dependency SHAs are appended in `outcome-capsule.json`; the original registry
dependency on the Scalar owner task remains. The registry has no dependency-edit
operation. No worker's pushed history was rebased or force-pushed.

## Evidence

`full-build01-result.json` binds all 883 Lean/configuration inputs and the lossless
wrapper log to the exact source. The private snapshot preserves genuine prior
source/cache metadata, with 878 unchanged inputs retaining actual mtimes. The
build compiled 22 changed modules. All 880 project ileans are present and fresh.
The independent review rehashed all 7040 artifact records, source Git blobs,
receipt and log; it also repeated the source census. The standalone UnitaryBorel
leaf source and artifacts exactly match the earlier explicit checked build.

`dashboard-validation.json` verifies unchanged source hashes and actual mtimes
after all producers. Strict Atlas generation and binary round-trip passed;
final JavaScript validation passed. The ordinary smoke test passed all hard
assertions with one soft warning. The separate actual-data browser test uses
the real local Worker/KV payload, with no API interception. Atlas
`{d['atlas_hash']}` contains {d['atlas_nodes']} nodes. The six constructions are
definitions with pure dependency closures; the two field laws are theorems
with their surviving model dependencies visible. Screenshots and detailed
assertions are retained in `browser01/`.

These are incremental local-build and browser checks, not an independent clean
kernel replay or public deployment. Prior admissions and rigor findings remain
visible. Source preservation audits and failed/passing proof attempts remain in
the individual helper and Scalar META reports.

## Handoff

The local preview is **{d['local_url']}**. No source under Validation, foreign
checkout, canonical report store, main branch, or public dashboard was changed
by this worker. Gemini's concurrent experimental work and Claude's assessment
remain separate. The named integrator must review and merge the fixed submitted
SHA with concurrent work, run canonical build/dashboard gates, update historical
MathLibDebt annotations for the two retired names, publish, and verify readback
before marking the claim integrated. Keep the historical axiom-name strings.

Reproduce this checkpoint with the local `prepare-snapshot.py`, then
`bash scripts/lake-build.sh`, `finish-build.py`, the normal payload-only producer,
strict Atlas generation, and the selected `full-build01-result.json` surface
receipt. The parent `preview-server.cjs` loads actual generated data, and this
directory's `browser-check.cjs` checks the complete eight-retirement surface.
'''
(m / 'report.md').write_text(text)
print('Wrote eight-retirement handoff:', d['browser_assertions'], 'browser checks')
