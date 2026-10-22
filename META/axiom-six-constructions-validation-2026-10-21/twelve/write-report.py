"""Write the final twelve-retirement handoff from completed source-bound checks."""
from pathlib import Path
import datetime
import json

m = Path(__file__).resolve().parent
load = lambda name: json.loads((m / name).read_text())
d, b, c, l, s = [load(f) for f in [
    'dashboard-validation.json', 'full-build01-result.json', 'axiom-census.json',
    'build-lineage.json', 'snapshot-before.json']]
review = load('independent-build-review.json')
submissions = load('component-submissions.json')
remaining = load('axiom-census-remaining.json')
scalar_remaining = [a for a in remaining if a['file'].endswith('/ScalarField.lean')]
assert d['browser_pass'] and b['exit_code'] == 0 and l['passed']
assert d['source_commit'] == b['revision'] == c['candidate_commit']
assert review['passed'] and review['source_commit'] == b['revision']
assert d['axiom_count'] == c['candidate_count'] == 112
assert len(c['removed']) == 12 and not c['added'] and len(scalar_remaining) == 6
names = '\n'.join('- `' + a['name'] + '`' for a in scalar_remaining)
text = f'''# Twelve axiom retirements: actual constructions and vacuum uniqueness

Fixed source **`{b['revision']}`** passes the full wrapper build with
**{b['jobs']} jobs**. Independent source census confirms **124 → 112 axioms**,
exactly twelve removed and zero added. The generated local dashboard passed
**{d['browser_assertions']} actual-data browser assertions**, including the visible
count, axiom ledger, exact build receipt, Atlas classifications and source viewer.

## Mathematical changes

| Original assumptions retired | Count | Replacement |
|---|---:|---|
| G₂ carrier, group and topology | 3 | Actual Cayley–Dickson octonion automorphisms |
| Spin10 carrier, group and topology | 3 | Actual Euclidean Clifford spin group |
| Scalar representation multiplication, domain invariance and unitarity | 3 | Dense vacuum-word covariance and completed Fock estimates |
| Scalar momentum data and translation-generator tie | 2 | Actual strongly continuous coordinate groups and their Stone generators |
| Scalar vacuum uniqueness | 1 | Spatial weak mixing on the completed Fock space |

Original declaration names and types are preserved. The Lie-group constructions
do not discharge their remaining compact-simple properties. ScalarField still
assumes representation data, covariance and vacuum invariance; the retired
consequences are derived from these genuine premises.

The final continuation proves vacuum uniqueness from actual spatial translations.
Weighted mass-shell L2 matrix coefficients tend to zero along a nonzero spatial
direction, using Fourier Riemann–Lebesgue with an explicitly integrable weighted
pairing. Fock contraction identities extend decay to positive particle sectors;
density and the uniform isometry estimate extend it to the completed space.
Consequently every invariant vector is a complex multiple of the actual vacuum.
The exact original invariant-vector statement is preserved, including its full
Poincare invariance premise. The proof needs no spectral condition, joint
spectral measure, momentum generator data or previous uniqueness assumption.

The translation construction proves all coordinate Fourier phases and L2 strong
continuity, then completed Fock strong continuity, unitary operators and group
laws. Only afterwards are Stone generators defined. Neither the former momentum
axiom nor its translation tie supplies the continuity being proved.

The six remaining Scalar model assumptions are:

{names}

New support theorems have only the standard logical axioms `propext`,
`Classical.choice`, and `Quot.sound`. The final uniqueness theorem additionally
depends only on representation data, covariance and vacuum invariance. Whole
constructor closure still contains all six model assumptions above. This is not
a claim that the complete scalar-field construction or project is axiom-free.

## Fixed submissions and review

The final Scalar submission is **`{submissions['scalar_tip']}`**, with source
checkpoint `{submissions['scalar_source_commit']}` and source SHA256
`{submissions['scalar_source_sha256']}`. The reviewed weak-mixing helpers are
`{submissions['weighted_phase_tip']}` and `{submissions['fock_weak_mixing_tip']}`.
Normal signed merges combine the fixed tips; no pushed history was rewritten.
The original mathematical reports, failed attempts, preservation checks,
dependency guards and independent reviews remain in their component META paths.

The previous eleven-retirement checkpoint is unchanged in `../eleven/`:
source `0756a92cbfbdbd965023e6c17d6b539cf8765c4b`, signed submitted evidence
`15d86a3e29318816cbae0e9a2fc48b069d0aecad`, 9,200 full-build jobs and 88 actual-data
browser assertions. Earlier six, eight and nine checkpoints remain intact.

The final receipt binds {s['input_count']} Lean/configuration inputs to the exact
source and lossless wrapper log. {s['unchanged_inputs_preserved_count']} unchanged
inputs preserve their actual predecessor mtimes. The wrapper rebuilt
{len(l['genuinely_built_modules'])} modules. Every project ilean is present and
fresh; {len(l['project_artifacts_after'])} artifact hashes, sizes and actual mtimes
are recorded. An independent reviewer rechecked the source/configuration blobs,
artifact records and source census. The unimported UnitaryBorel support leaf
retains the identical source and genuine artifacts from its explicit build.
No timestamps were normalized. This is an incremental local build with recorded
cache lineage, not an independent clean kernel replay.

## Dashboard and integration

Normal payload-only generation refreshed the private report stores. All input
hashes and actual mtimes remained unchanged afterwards. Strict Atlas generation,
binary round-trip, frontend build and final JavaScript syntax checks passed.
Atlas retains its reported documentation-coverage warning; this does not affect
the count or classifications. Ordinary dashboard smoke passed its hard checks;
its soft warnings remain in
`smoke01.log`. The separate actual-data browser test uses no API interception.

Atlas `{d['atlas_hash']}` contains {d['atlas_nodes']} nodes. Six Lie-group
definitions retain pure closures. The five Scalar theorems and constructed
momentum definition show their surviving model dependencies. The axiom ledger
excludes all twelve retired declarations and retains the compact-simple
assumptions. Screenshots and exact source-byte/line checks are in `browser01/`.

The checked local preview is **{d['local_url']}**. This worker did not modify
Gemini's experimental-validation sources, Claude's assessment, the canonical
checkout or its reports, main, or production. The branch deliberately preserves
its fixed baseline; newer concurrent main changes require canonical integration
and a new combined build. See `concurrency-readback.json` for the latest observed
main/public state and `integration-review.json` for the overlap review.

The named integrator owns canonical review, integration, report regeneration,
catalogue annotations, full gates, publication and public readback. The prepared
comment-only catalogue patch is a proposal, not an applied canonical change.
It preserves historical strings and plans; reconcile concurrent edits before
applying it. Submission, integration and publication remain distinct states.
Existing admissions and rigor findings remain visible.

Reproduce with the exact source, private writable cache and recorded lineage,
repository build wrapper, normal payload-only producer, strict Atlas producer,
explicit twelve-build surface receipt and actual-data browser test. The local
preview harness loads locally generated data and never contacts production KV.
'''
(m / 'report.md').write_text(text)
capsule = dict(
    authored_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
    agent='Codex axiom construction validation worker',
    investigation='axiom-six-constructions-validation-2026-10-21', session_id=None,
    source_commit=b['revision'], previous_checked_source='0756a92cbfbdbd965023e6c17d6b539cf8765c4b',
    previous_submission='15d86a3e29318816cbae0e9a2fc48b069d0aecad',
    fixed_submissions=submissions,
    outcome=f"Full wrapper PASS {b['jobs']}; {s['input_count']} unchanged inputs; census124 to112, twelve removed, zero added; actual dashboard PASS {d['browser_assertions']} assertions.",
    decision='Derive vacuum uniqueness from actual spatial weak mixing, without spectral or generator assumptions. Preserve all original statements and earlier checkpoints.',
    coordination='Private worker evidence only; no canonical lifecycle, Validation edits, main push or publication.',
    remaining='Six Scalar model axioms; canonical review, integration, catalogue annotations, gates, publication and public readback.',
    grade='Local incremental build and actual-data browser checks; not independent clean kernel replay or public deployment')
(m / 'outcome-capsule.json').write_text(json.dumps(capsule, indent=2) + '\n')
print('Wrote twelve-retirement handoff:', d['browser_assertions'], 'browser checks')
