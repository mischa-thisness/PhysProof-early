"""Write the eleven-retirement handoff after source-bound local checks pass."""
from pathlib import Path
import datetime
import json

m = Path(__file__).resolve().parent
d = json.loads((m / 'dashboard-validation.json').read_text())
b = json.loads((m / 'full-build01-result.json').read_text())
c = json.loads((m / 'axiom-census.json').read_text())
l = json.loads((m / 'build-lineage.json').read_text())
s = json.loads((m / 'snapshot-before.json').read_text())
review = json.loads((m / 'independent-build-review.json').read_text())
submissions = json.loads((m / 'component-submissions.json').read_text())
remaining = json.loads((m / 'axiom-census-remaining.json').read_text())
scalar_remaining = [a for a in remaining if a['file'].endswith('/ScalarField.lean')]
assert d['browser_pass'] and b['exit_code'] == 0 and l['passed']
assert d['source_commit'] == b['revision'] == c['candidate_commit']
assert review['passed'] and review['source_commit'] == b['revision']
assert d['axiom_count'] == c['candidate_count'] == 113
assert len(c['removed']) == 11 and not c['added'] and len(scalar_remaining) == 7
text = f'''# Eleven axiom retirements: checked translation generators

Fixed source **`{b['revision']}`** passes the full wrapper build with
**{b['jobs']} jobs**. Independent source census confirms **124 → 113 axioms**,
exactly eleven removed and zero added. The actual generated dashboard passed
**{d['browser_assertions']} browser assertions**, including its visible count,
axiom ledger, exact build receipt, Atlas classifications and source viewer.

The complete nine-retirement checkpoint remains unchanged in `../nine/`:
source `eff4942efa8a36ba62c3898bb9ce037f12cc6ca3`, signed submitted evidence
`1bb0438adc597cbbab9c4033246a0da931bb9043`, 9,198 full-build jobs, and 74
actual-data browser assertions. The earlier six/eight checkpoints also remain.
Any subsequent vacuum-uniqueness investigation is not counted here.

## What changed

The previous nine retirements construct the actual G2 and Spin10 carrier,
group and topology data, and derive ScalarField multiplication, finite-particle
domain invariance and inner-product preservation from covariance and vacuum
invariance. The exact original names and types are preserved. Compact-simple
Lie-group properties and the underlying Poincare representation assumptions
remain explicit; this is not a proof of all their remaining properties.

This continuation retires two further original declarations:

- `freeScalarField_energyMomentumOp_axiom` is now the definition of the
  actual coordinate-translation groups' Stone generators.
- `freeScalarField_translations_generated_axiom` is now a theorem identifying
  those groups with the original representation and their full generator graphs.

The construction proves the Fourier phase formula in every coordinate. For
arbitrary measurable real frequency, multiplication by `exp(I*t*frequency)`
is a strongly continuous L2 isometry group, proved with dominated convergence.
Covariance identifies the representation's one-particle action on the actual
dense mass-shell labels with these phases. Exact pure-tensor Fock action and a
uniform isometry estimate extend orbit continuity to every completed Fock
state. Previously proved representation laws and the inverse transformation
give genuine unitary operators and the additive group law.

Only after that group is constructed are its generators defined. The old
momentum-data axiom and old translation tie are excluded from the construction's
dependency closure. The original generator tie follows by the constructed
group and reflexive full-graph inclusions. This does not assume strong continuity
through the axiom being retired. The remaining momentum-dependent declarations
are moved with preservation checks. The whole ScalarField constructor retains
seven model axioms; the support mathematics uses only Lean's standard three.

## Fixed submissions and evidence

The Scalar owner submitted **`{submissions['scalar_tip']}`**. Its reviewed helper
dependencies are phase multiplication
`c89168a632911e08070069631e71ebd00031a5a4` and completed Fock continuity
`0812dd708c389a6b8f809bacdb54f3d99308cda8`. All earlier fixed submissions and
their reviews are retained in the nine-retirement handoff. Normal signed merges
combine these exact tips; no worker history was rewritten.

The full-build receipt binds {s['input_count']} Lean/configuration inputs to
this exact source and lossless wrapper log. {s['unchanged_inputs_preserved_count']}
unchanged inputs preserve their actual predecessor mtimes. The wrapper rebuilt
{len(l['genuinely_built_modules'])} modules. Every project ilean is present and
fresh; the receipt retains {len(l['project_artifacts_after'])} artifact hashes,
sizes and mtimes. An independent reviewer rechecked source/configuration blobs,
artifact records and the source census. The unimported UnitaryBorel support leaf
retains the identical source and genuine artifacts from its explicit build.
No timestamps were normalized and no cached result is called a clean replay.

Independent review caught an old destination string in the copied receipt
finisher. Only metadata in the disposable eleven snapshot was affected. The
inherited nine receipt/log were restored from their exact Git blobs, and the
unchanged eleven receipt/log were copied to the explicit eleven path before
frontend bundling. `receipt-path-repair.json` records all hashes and confirms
every Lean/configuration input and authoritative receipt stayed unchanged.

Normal payload-only generation refreshed the candidate's private report stores.
After all producers, every Lean/configuration input hash and actual mtime still
matches the build. Strict Atlas generation, binary round-trip and final
JavaScript syntax checks passed. Ordinary dashboard smoke passed its hard
assertions; any soft warning is retained in `smoke01.log`.

The separate actual-data browser test has no API interception. Atlas
`{d['atlas_hash']}` contains {d['atlas_nodes']} nodes. Six Lie-group definitions
retain pure closures; the four Scalar theorems and constructed momentum
definition show their surviving model dependencies. The ledger excludes all
eleven retired axioms and retains the compact-simple assumptions. Screenshots,
source-byte/line checks, count and exact build-receipt checks are in `browser01/`.

## Integration and publication

The checked local preview is **{d['local_url']}**. This is incremental local-build
and browser evidence, not independent clean kernel replay or public deployment.
Gemini's experimental-validation claims, Claude's assessment, the canonical
checkout, its reports, main and production dashboard were not modified by this
worker. Prior admissions and rigor findings remain visible.

The named integrator owns canonical review, integration, report regeneration,
catalogue annotations, full gates, publication and public readback. Historical
ledger strings should remain with dated retirement followups. The prepared
comment-only annotation patch is a proposal for that owner, not an applied or
validated canonical change. Reconcile concurrent edits before applying it.
Keep submission, integration and publication distinct in the registry.

Reproduction scripts and complete local receipts are in this directory. Use
the exact source, a private writable cache with honest lineage, the repository
build wrapper, normal payload-only producer, strict Atlas producer, selected
surface receipt, and the actual-data browser test. The parent preview harness
loads only locally generated data and never contacts production KV.
'''
(m / 'report.md').write_text(text)
capsule = dict(
    authored_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
    agent='Codex axiom construction validation worker',
    investigation='axiom-six-constructions-validation-2026-10-21', session_id=None,
    source_commit=b['revision'], previous_checked_source='eff4942efa8a36ba62c3898bb9ce037f12cc6ca3',
    previous_submission='1bb0438adc597cbbab9c4033246a0da931bb9043',
    fixed_submissions=submissions,
    outcome=f"Full wrapper PASS {b['jobs']}; {s['input_count']} unchanged inputs; census124 to113, eleven removed, zero added; actual dashboard PASS {d['browser_assertions']} assertions.",
    decision='Construct actual coordinate-translation groups without the former data/tie axioms, then define their generators. Preserve all earlier completed checkpoints.',
    coordination='Private worker evidence and source validation only; no canonical lifecycle, Validation edits, main push or publication.',
    remaining='Canonical review, integration, catalogue annotations, gates, publication and readback. Later proof investigations are excluded.',
    grade='Local incremental build and actual-data browser checks; not independent clean kernel replay or public deployment')
(m / 'outcome-capsule.json').write_text(json.dumps(capsule, indent=2) + '\n')
print('Wrote eleven-retirement handoff:', d['browser_assertions'], 'browser checks')
