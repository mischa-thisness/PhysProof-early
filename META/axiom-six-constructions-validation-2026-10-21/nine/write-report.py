"""Write this checkpoint's handoff after the actual build and browser checks."""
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
assert d['browser_pass'] and b['exit_code'] == 0 and l['passed']
assert d['source_commit'] == b['revision'] == c['candidate_commit']
assert review['passed'] and review['source_commit'] == b['revision']
assert d['axiom_count'] == c['candidate_count'] == 115
assert len(c['removed']) == 9 and not c['added']
text = f'''# Nine axiom retirements: checked continuation

Fixed source **`{b['revision']}`** passes the full wrapper build with
**{b['jobs']} jobs**. Source census confirms **124 → 115 axioms**, exactly nine
removed and zero added. The actual generated dashboard passed
**{d['browser_assertions']} browser assertions**, including its visible count,
ledger, exact build receipt, Atlas classification, and source viewer.

This is a third checkpoint. The six-retirement source, build, reports, screenshots,
and submitted tip `e13ccd9bbe00d39ee5f18b277d2e6dbc9716afda` remain unchanged in
the parent directory. The eight-retirement source
`2ef06f89d59ecd4f319d30b61b73628970e096c9`, completed evidence tip
`2a0966b3271b09b6e12d0f4c5021f7405edb8339`, and the `eight/` evidence remain
unchanged. Later translation-generator investigations are not counted here.

## Changes and mathematical scope

Six replacements construct the G2 and Spin10 carriers, group laws, and
topologies. Their compact-simple property axioms remain. Three further
retirements preserve the exact original private names and signatures:

- `freeScalarField_poincareRep_mul_axiom`.
- `freeScalarField_poincareRep_domain_axiom`.
- `freeScalarField_poincareRep_unitary_axiom`.

Actual mass-shell restrictions have dense complex span. The completed bosonic
Fock construction proves vacuum-word cyclicity, and more precisely that the
closure of words of length at most N equals the closed particle cutoff N.
Covariance preserves word length. Boundedness extends preservation to each
completed cutoff, proving domain invariance. Covariance, vacuum invariance, and
the actual test-function action law identify multiplication on a dense span.

For unitarity, bounded covariance and reversible label action construct the
actual one-particle isometry. Factorial growth of repeated creation states forces
its contraction bound, and the reverse label action proves the opposite bound.
The completed Fock intertwining theorem then proves inner-product preservation
on pure tensors, their finite span, and finally all states by continuity. This is
the original unitarity statement. No extra group law, identity, domain-invariance,
or unitarity assumption is introduced. No unbounded field is applied to a
full-space limit.

Each retired field law retains exactly the existing representation data,
covariance, and vacuum-invariance assumptions, plus Lean's standard three
axioms. The pure analytic support has only the standard three. The complete
ScalarField constructor retains nine model assumptions and no `sorryAx`.
Source preservation checks retain the original constructor and earlier identity,
multiplication, and domain proof code. Independent final Scalar review passed at
source SHA256 `b1c99046a34e542ab7c85f1795b55e1a3daccdb110bdeab7636c3c817bec04a1`.

## Fixed dependencies

The signed Scalar continuation `9277b0469ea9a41d85763866dcb2c2bee79958c0`
contains the following fixed, independently reviewed helper submissions:

- Fock cyclicity/cutoffs: `550614612582d00b1581af2b438aff08ae0389d2`.
- Cyclic covariance: `9a20f9a200f440eb926530a84eb60ed46d7fd9d6`.
- Poincare action law: `bd0939c63d628c055e59ac91c8a812f82d866640`.
- One-particle rigidity: `c772b8d75580d7b93690b6ed0ed65d884ae1a44c`.
- Fock isometric intertwining: `93e2ea0a2b73d85174f12f3d8038e297c269c3f0`.

The original construction submissions are G2
`50221a2ea463864374834e935a0ad860bc3536c5` and Spin10
`58dac9a047fbc44a216fd9e02b7276596499ffbf`. Unitary Borel conjugation support
`ce519c00a59fbf7ecfe894ac61c51c2cafff35c2` retires no axiom itself. All were
combined through normal merges. Fixed dependencies are recorded in the authored
capsule; the original registry dependency on the Scalar owner remains. The
registry has no dependency-edit operation. No pushed history was rewritten.

## Evidence

`full-build01-result.json` binds all {s['input_count']} Lean/configuration inputs
and the lossless wrapper log to the exact source. The private snapshot preserves
genuine prior source/cache metadata, with
{s['unchanged_inputs_preserved_count']} unchanged inputs retaining actual mtimes.
The build compiled {len(l['genuinely_built_modules'])} changed modules. Every
project ilean is present and fresh; {len(l['project_artifacts_after'])} artifact
records were independently rehashed against their recorded sizes and actual
mtimes. Independent review also checked every source/configuration input
against its exact Git blob and repeated the source census. The standalone UnitaryBorel leaf was
explicitly built at the first checkpoint; its source and actual artifacts are
unchanged in the retained cache. No timestamps were normalized.

`dashboard-validation.json` verifies unchanged source hashes and actual mtimes
after all producers. Strict Atlas generation and binary round-trip passed;
final JavaScript validation passed. The ordinary smoke test passed all hard
assertions with one soft warning. The separate actual-data browser test uses
the real local Worker/KV payload, with no API interception. Atlas
`{d['atlas_hash']}` contains {d['atlas_nodes']} nodes. Six constructions appear as
definitions with pure dependency closures; the three field laws appear as
theorems with their surviving model dependencies visible. Screenshots and
detailed assertions are retained in `browser01/`.

These are incremental local-build and browser checks, not an independent clean
kernel replay or public deployment. Prior admissions and rigor findings remain
visible. Source preservation audits and failed/passing proof attempts remain in
the individual helper and Scalar META reports.

## Handoff

The local preview is **{d['local_url']}**. No source under Validation, foreign
checkout, canonical report store, main branch, or public dashboard was changed
by this worker. Gemini's concurrent experimental work and Claude's assessment
remain separate. The named integrator must review and merge the fixed submitted
SHA with concurrent work, run canonical build/dashboard gates, annotate the
historical MathLibDebt records for the three retired field-law names, publish,
and verify readback before marking the claim integrated. Keep historical
axiom-name strings. The source count is established independently from those
historical references.

`integrator-catalogue-annotations.patch` is a prepared comment-only followup for
the three historical ledger entries. It passed `git apply --check` against this
candidate and has not been applied. Its companion JSON binds the patch and base
file hashes. The integrator should reconcile concurrent catalogue edits first.

Reproduce this checkpoint with `prepare-snapshot.py`, then the full
`bash scripts/lake-build.sh`, `finish-build.py`, the normal payload-only producer,
strict Atlas generation, and the selected `full-build01-result.json` surface
receipt. The parent `preview-server.cjs` loads actual generated data, and this
directory's `browser-check.cjs` checks the complete nine-retirement surface.
'''
(m / 'report.md').write_text(text)
capsule = dict(
    authored_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
    agent='Codex axiom construction validation worker',
    investigation='axiom-six-constructions-validation-2026-10-21', session_id=None,
    source_commit=b['revision'],
    previous_checked_source='2ef06f89d59ecd4f319d30b61b73628970e096c9',
    previous_evidence_tip='2a0966b3271b09b6e12d0f4c5021f7405edb8339',
    new_submission='9277b0469ea9a41d85763866dcb2c2bee79958c0',
    new_fixed_dependencies=[
        dict(task='fock-implementer-rigidity-2026-10-21', head='c772b8d75580d7b93690b6ed0ed65d884ae1a44c'),
        dict(task='fock-isometric-intertwiner-2026-10-21', head='93e2ea0a2b73d85174f12f3d8038e297c269c3f0')],
    outcome=f"Full wrapper PASS {b['jobs']}; {s['input_count']} unchanged inputs; census124 to115, nine removed, zero added; actual dashboard PASS {d['browser_assertions']} assertions.",
    decision='Append a separate source-bound nine-retirement build and dashboard checkpoint, preserving all earlier evidence. Later translation-generator work is not counted.',
    coordination='No canonical lifecycle, validation source, main push, global-store write or publication. Generated stores only in owned private snapshot. Foreign Gemini and Claude work preserved.',
    remaining='Canonical review, integration, catalogue annotation, full gates, publication and public readback.',
    grade='Local incremental build and actual-data browser checks; not independent clean kernel replay or public deployment')
(m / 'outcome-capsule.json').write_text(json.dumps(capsule, indent=2) + '\n')
print('Wrote nine-retirement handoff:', d['browser_assertions'], 'browser checks')
