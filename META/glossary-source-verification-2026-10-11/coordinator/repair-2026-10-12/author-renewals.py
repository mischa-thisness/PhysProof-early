"""Apply individually reviewed findings; retain every previous authored receipt.

Run only after the reviewed C2b dependency is merged. Each source locator and
finding below came from direct comparison by the read-only glossary reviewer.
This script binds that completed review; it does not infer review from hashes.
"""
import copy
import datetime
import hashlib
import json
from pathlib import Path
import runpy
import subprocess
from zoneinfo import ZoneInfo

ROOT = Path.cwd()
OUT = Path(__file__).resolve().parent
COV = runpy.run_path(str(ROOT / 'scripts/check-glossary-coverage.py'))
HEAD = subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip()
TODAY = datetime.datetime.now(ZoneInfo('America/Denver')).date().isoformat()

# Each tuple is a reviewed locator plus what that source establishes.
SOURCES = {
    'session': [
        ('docs/SESSION-CONTINUITY.md', '7-57', 'Distinct record purposes, explicit session assignment and investigation-only receipts.'),
        ('docs/COORDINATION.md', 'Roles and scope', 'The integrator reserves sessions; C2/C2b registry safeguards do not alter this division of work.')],
    'supersession': [
        ('Makefile', 'supersession target, 271-303', 'Calibration, core startup, guards and dashboard regeneration; intervening Makefile changes only add test targets.'),
        ('docs/COORDINATION.md', 'Roles and scope', 'Global lifecycle belongs to the integrator; registry receipt checks add no worker publication authority.')],
    'autonomy-levels': [
        ('DIRECTIVES.md', 'Autonomy widened on four axes; Coordination revision', 'Standing L2 tooling authority and current worker/integrator boundaries.'),
        ('AUTONOMY.md', '28-103, 118-123', 'Action taxonomy and claimed-scope/role constraints.'),
        ('docs/COORDINATION.md', 'Roles and scope; Before writing', 'Already approved scope need not be approved again. Caller attribution and receipt verification are cooperative checks, not authentication of authorization.')],
    'session-objective': [
        ('scripts/compose-briefing.py', '757-767, 851-861', 'Primary objective and fallback selection from priorities, regime and blockers.'),
        ('docs/COORDINATION.md', 'Roles and scope', 'A planning objective does not reserve a session. C2/C2b leave explicit integrator assignment intact.')],
    'release-audit': [
        ('scripts/release-audit.py', '240-389, 493-512', 'Configured blockers and SHAPED/RELEASE_READY evaluations consume project criteria and reports.'),
        ('docs/COORDINATION.md', 'Integrator dispositions; Validation and handoff', 'Integration receipt verification does not certify scientific review, full checks or publication; a release-audit result remains bounded by its inputs.')],
    'parallel-session': [
        ('docs/COORDINATION.md', 'Roles and scope; Before writing; Shared registry; Validation and handoff', 'Each writer needs its own checkout, branch and claim; explicit session assignment and interface coordination remain necessary. Bounded lock waits and cwd-bound reissue do not fence arbitrary writers.')],
    'worktree-isolation': [
        ('docs/COORDINATION.md', 'Before writing; Shared registry; Validation and handoff', 'Separate checkouts and writable build caches share Git administration. GIT environment stripping and caller-cwd checks protect registry operations without creating separate repositories or publication authority.')],
    'coordination-integrator': [
        ('docs/COORDINATION.md', 'Roles and scope; Integrator dispositions', 'The active loop or explicitly assigned Claude thread owns integration. Committed-receipt verification is distinct from authorization, scientific review and publication.'),
        ('scripts/coordination.py', '125-158: evidence_blob and verify_submission_evidence; 475-522: integrator disposition', 'Role/actor/authorization are cooperative assertions; integration validates submitted head, tree, receipt blobs and ancestry without merging or publishing.')],
    'path-claim': [
        ('docs/COORDINATION.md', 'Shared registry; reissue and ownership recovery', 'Unreleased overlapping claims remain blocking even when stale; caller identity/cwd attribution and same-worktree token rotation do not make tokens filesystem capabilities.'),
        ('scripts/coordination.py', '335-411: owner_location, owned, reissue and claim', 'Literal overlapping scope rejection and named-worktree ownership persist; C2b refuses token reissue from outside the recorded worktree.')],
    'verified-handoff': [
        ('docs/COORDINATION.md', 'Shared registry; owner handoff procedure', 'Exact committed source tip, origin tracking reachability, prepared destination and explicit transfer; remote freshness and recipient acceptance remain separate.'),
        ('scripts/coordination.py', '425-448: Registry.operation handoff branch', 'Clean source/destination scopes, matching committed tips and named handoff branch precede ownership rotation. C2b changes reissue/integrate, not handoff guarantees.')],
    'falsifiability': [
        ('PhysProof/Validation/TestablePrediction.lean', '132-170', 'Whole-interval consistency and the exact modus-tollens falsify theorem.'),
        ('docs/VALIDATION-AS-PROOF.md', '13-29, 39-53, 109-120', 'Empirical inputs and theory-to-bound/model applicability assumptions remain external obligations.')],
    'validation-as-proof': [
        ('docs/VALIDATION-AS-PROOF.md', '13-29, 39-53, 109-120, 149-179', 'Separates encoded containment from measurement acquisition, physical derivation, applicability, axiom support and corpus completeness.'),
        ('PhysProof/Validation/TestablePrediction.lean', '132-169', 'Concrete scaffold and conditional falsification theorem implement the stated boundary.')],
    'empirical-pill': [
        ('dashboard/src/html/client-app.js', 'empirical pill construction; 2523-2528', 'The pill routes to the current empirical report through evRenderLoaded.'),
        ('docs/VALIDATION-AS-PROOF.md', '39-53, 109-114, 163-179', 'Registry totals include heterogeneous evidence and do not count independent experimental replications or uniform confidence tests.'),
        ('docs/DASHBOARD-GUIDE.md', '125-138', 'Current empirical report presents benchmark records, uncertainty atlas and individually interpreted verdicts.')],
    'testable-prediction': [
        ('PhysProof/Validation/TestablePrediction.lean', '132-150, 163-169', 'Measurement/bound pairing, interval containment and conditional falsification.'),
        ('docs/VALIDATION-AS-PROOF.md', '25-29, 109-120', 'Recorded input provenance and physical derivation remain separate from arithmetic containment or exclusion.')],
    'trust-pyramid': [
        ('docs/DASHBOARD-GUIDE.md', 'Routes; Status Bar; proof-kind breakdown modal', 'The paradigm route is retired; current proof-kind and axiom displays expose evidence grades.'),
        ('scripts/classify-proof-kind.py', '3-27; classification rules and output summary', 'Classification consumes detector/ledger signals; it does not establish specification adequacy.')],
    'universe-metrics': [
        ('docs/DASHBOARD-GUIDE.md', '92-121', 'Source/graph statistics, assumed energy and fingerprints; withdrawn Landauer-per-proof interpretation.'),
        ('scripts/compute-universe-metrics.py', '116-170, 279-314, 552-694', 'Graph measures, gzip ratios and assumed power/duration calculation; energy remains unmetered and Landauer-per-proof fields null.')],
    'integrity': [
        ('Makefile', 'INTEGRITY_CHECKS and integrity target, 386-391', 'Current explicit check inventory remains unchanged; intervening edits only add two regression targets under test.')],
    'obligations': [
        ('scripts/proof-obligations.py', '142-202, 216-243', 'Gathers source signatures, hypotheses, blockers, sketch progress and suggestions; it consumes rather than verifies sketches.'),
        ('Makefile', 'obligations target, 971-976', 'Default top-five and TARGET dispatch remain unchanged by the added regression targets.')],
}

entries = json.loads((ROOT / 'dashboard/src/data/glossary-entries.json').read_text())
assert {e['id'] for e in entries if COV['review_freshness'](e)['stale']} == set(SOURCES)
by_id = {e['id']: e for e in entries}
entry = by_id['szilard-engine']
old_scope = entry['html'].split('<p class="entry-scope">')[1].split('</p>')[0]
new_scope = ('This is an ideal cycle and average-work statement, not a payoff for every individual bit-processing operation. '
             'PhysProof stores a rounded theoretical ceiling of 0.693 in W/kT units; dividing that stored value by 0.693 yields 1 by arithmetic. '
             'Its separate Landauer comparison uses the stored value 0.99 ± 0.04, which LandauerTest.lean explicitly marks as a known value defect, '
             'not a verified experimental interval. Neither theorem derives the thermodynamic cycle or independently validates those input data.')
entry['html'] = entry['html'].replace(old_scope, new_scope).replace('PhysProof/Validation/InformationEngineTest.lean', 'PhysProof/Validation/LandauerTest.lean')
SOURCES['szilard-engine'] = [
    ('https://arxiv.org/html/1402.5907', 'Original-engine discussion, Figure 1 and reversible-limit argument', 'Ideal cycle and reversible average work kBT ln 2; memory accounting.'),
    ('PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean', '233-238, 254-262', 'Encoded Landauer comparison and arithmetic normalization of the rounded 0.693 ceiling.'),
    ('PhysProof/Validation/LandauerTest.lean', '184-203', 'Explicit known value-defect disclosure for the retained 0.99 +/- 0.04 record; not verified experimental evidence.')]

entry = by_id['precision-ladder']
entry['html'] = ('<p class="entry-definition">A precision ladder compares reported relative uncertainties, uncertainty divided by the absolute central value, '
                 'on a logarithmic axis. PhysProof’s current empirical report presents this comparison as an uncertainty atlas, grouped by domain.</p>\n'
                 '<p class="entry-scope">A plotted record needs a finite nonzero central value and a finite positive uncertainty. Records without a usable ratio '
                 'remain available in the list. The displayed uncertainty is not automatically a standard deviation or confidence interval, and smaller relative '
                 'uncertainty is not a uniform measure of statistical significance or proof strength.</p>\n'
                 '<p>Sources: <code>dashboard/src/html/client-app.js</code> (older precision-ladder function), '
                 '<code>dashboard/src/html/validation-report.js</code> (current uncertainty atlas), <code>docs/DASHBOARD-GUIDE.md</code> and '
                 '<a href="https://physics.nist.gov/cuu/Uncertainty/coverage.html" target="_blank" rel="noopener">NIST uncertainty conventions</a>.</p>\n')
SOURCES['precision-ladder'] = [
    ('dashboard/src/html/client-app.js', '2344-2398', 'Named older vzPrecisionLadder implementation; the current empirical route uses evRenderLoaded.'),
    ('dashboard/src/html/validation-report.js', '26-29, 83-104', 'Finite positive uncertainty and finite nonzero central value; log10 ratio positions and unplottable records retained in the list.'),
    ('docs/DASHBOARD-GUIDE.md', '125-138', 'Names the current empirical report an uncertainty atlas.'),
    ('https://physics.nist.gov/cuu/Uncertainty/coverage.html', 'Expanded uncertainty and coverage factor', 'Distinguishes standard and expanded uncertainty and their confidence conventions.')]

for id, inspected in SOURCES.items():
    entry = by_id[id]
    previous = copy.deepcopy(entry['review']['receipt'])
    evidence = []
    for path, locator, support in inspected:
        local = not path.startswith('https://')
        data = (ROOT / path).read_bytes() if local else None
        if local:
            assert data == subprocess.check_output(['git', 'show', HEAD + ':' + path]), path + ' has uncommitted source changes'
        evidence.append({'path_or_url': path, 'lines_or_sections': locator, 'supports': support,
                         'revision_or_access_date': 'Git revision ' + HEAD if local else 'accessed ' + TODAY,
                         'sha256_if_local': hashlib.sha256(data).hexdigest() if local else None})
    corrected = id in ('szilard-engine', 'precision-ladder')
    scope = ('Corrected the encoded Landauer defect disclosure and its source; preserved the ideal-cycle and arithmetic-only qualifications.' if id == 'szilard-engine' else
             'Distinguished the older named precision ladder from the current uncertainty atlas; checked ratio eligibility and uncertainty-convention limits.' if id == 'precision-ladder' else
             'Renewed the definition, scope and analogy against the integrated sources. Wording remains supported; individual findings below identify the relevant behavior and limits.')
    entry['review'] = {'date': TODAY, 'source_revision': HEAD, 'source': inspected[0][0],
                       'sources': [s[0] for s in inspected[1:]], 'scope': scope}
    entry['source_references'] = list(dict.fromkeys([s[0] for s in inspected]))
    if corrected:
        entry['editorial_review'] = {'date': TODAY, 'scope': scope}
    record = {'id': id, 'author': 'Codex (GPT-6), glossary source reviewer and coordinating repair agent',
              'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
              'supersedes_receipt': previous, 'entry': copy.deepcopy(entry),
              'evidence': {'sources': evidence, 'findings': [scope] + [s[2] for s in inspected],
                           'disposition': 'corrected-and-source-reviewed' if corrected else 'source-reviewed',
                           'limits': 'Source comparison only. No new Lean proof, kernel replay, physical validation or publication is claimed.'}}
    path = OUT / 'reviews' / (id + '.json')
    path.parent.mkdir(exist_ok=True)
    with path.open('x') as out:
        out.write(json.dumps(record, ensure_ascii=False, indent=2) + '\n')
    entry['review'].update(schema_version=2, content_sha256=COV['entry_fingerprint'](entry),
                          receipt={'path': path.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()},
                          source_snapshots=[{'path': e['path_or_url'], 'sha256': e['sha256_if_local']} for e in evidence if e['sha256_if_local']])
    assert COV['review_freshness'](entry) == {'bound': True, 'errors': [], 'stale': []}, id
(ROOT / 'dashboard/src/data/glossary-entries.json').write_text(json.dumps(entries, ensure_ascii=False, indent=2) + '\n')
print('Renewed 18 source reviews and corrected/reviewed 2 entries; previous receipts retained.')
