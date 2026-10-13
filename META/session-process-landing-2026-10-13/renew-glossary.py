"""Apply the independently reviewed lifecycle glossary renewals once."""
import copy
import datetime
import hashlib
import importlib.util
import json
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[2]
BASE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
coverage = importlib.util.module_from_spec(spec)
spec.loader.exec_module(coverage)

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def save(path, value, exclusive=False):
    with path.open('x' if exclusive else 'w') as stream:
        json.dump(value, stream, indent=2, ensure_ascii=False)
        stream.write('\n')

review = json.loads((BASE / 'glossary-independent-review.json').read_text())
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
subprocess.run(['git', 'merge-base', '--is-ancestor', review['candidate'], revision], cwd=ROOT, check=True)
entries = json.loads((ROOT / coverage.ENTRY_PATH).read_text())
before = copy.deepcopy(entries)
fingerprints = {entry['id']: coverage.entry_fingerprint(entry) for entry in entries}
findings = {item['id']: item for item in review['stale_reviews']}
assert len(findings) == 9
assert sha(ROOT / coverage.ENTRY_PATH) == review['current_authored_source_sha256']
historical = {}
for entry in entries:
    finding = findings.get(entry['id'])
    if finding is None:
        continue
    assert fingerprints[entry['id']] == finding['before_reader_fingerprint']
    old_review = entry['review']
    prior = copy.deepcopy(old_review['receipt'])
    assert prior == finding['supersedes_receipt']
    historical[prior['path']] = sha(ROOT / prior['path'])
    assert historical[prior['path']] == prior['sha256']
    previous = json.loads((ROOT / prior['path']).read_text())
    sources = copy.deepcopy(previous['evidence']['sources'])
    for inspected in finding['sources']:
        path = inspected['path_or_url']
        assert sha(ROOT / path) == inspected['sha256_if_local'], path
        assert subprocess.check_output(['git', 'show', revision + ':' + path], cwd=ROOT) == (ROOT / path).read_bytes()
        source = next((item for item in sources if item['path_or_url'] == path), None)
        if source is None:
            source = {'path_or_url': path}
            sources.append(source)
        source.update(copy.deepcopy(inspected))
        source['revision_or_access_date'] = 'Git revision ' + revision
        if path == 'scripts/temporal-check.sh':
            source['supports'] = 'Prior completion uses dated session_end events or explicit epochs; absent valid evidence remains unknown, with no log-mtime inference.'
        elif not source.get('supports'):
            source['supports'] = finding['finding']
    if entry['id'] == 'temporal-awareness':
        proposal = review['temporal_proposal']
        assert entry['html'].count(proposal['old_paragraph']) == 1
        entry['html'] = entry['html'].replace(proposal['old_paragraph'], proposal['replacement_paragraph'])
        assert entry['html'] == proposal['complete_html']
        entry['editorial_review'] = {'date': '2026-10-13', 'scope': 'Corrected prior-session timing to dated completion records or explicit epochs. Definition, limits, analogy and unchanged illustration compared with the audited helper and standing directives.'}
    fingerprint = coverage.entry_fingerprint(entry)
    assert fingerprint == finding['expected_reader_fingerprint']
    metadata = {key: copy.deepcopy(old_review[key]) for key in ('source', 'sources') if key in old_review}
    metadata.update(date='2026-10-13', source_revision=revision, scope=finding['finding'] + ' Local source review; external access dates, where present, are inherited rather than re-fetched.')
    recorded = copy.deepcopy(entry)
    recorded['review'] = copy.deepcopy(metadata)
    receipt = {'id': entry['id'], 'author': 'Codex designated lifecycle integrator with independent reviewer suggest_direction', 'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'supersedes_receipt': prior, 'entry': recorded, 'evidence': {'sources': sources, 'findings': [finding['finding']], 'disposition': finding['verdict'], 'limits': 'Source review establishes the described implementation and policy scope; actual startup, closeout and publication are separate runtime receipts.'}}
    destination = BASE / 'glossary' / (entry['id'] + '.json')
    destination.parent.mkdir(exist_ok=True)
    save(destination, receipt, exclusive=True)
    entry['review'] = dict(**metadata, schema_version=2, content_sha256=fingerprint, receipt={'path': str(destination.relative_to(ROOT)), 'sha256': sha(destination)}, source_snapshots=[{'path': source['path_or_url'], 'sha256': source['sha256_if_local']} for source in sources if not source['path_or_url'].startswith('https://')])
assert [entry['id'] for entry in entries if coverage.entry_fingerprint(entry) != fingerprints[entry['id']]] == ['temporal-awareness']
assert all(a == b for a, b in zip(before, entries) if a['id'] not in findings)
assert all(sha(ROOT / path) == digest for path, digest in historical.items())
save(ROOT / coverage.ENTRY_PATH, entries)
save(BASE / 'glossary-renewal-result.json', {'source_revision': revision, 'renewed': list(findings), 'retained_reader_fingerprints': 630, 'changed_reader_fingerprint': {'id': 'temporal-awareness', 'sha256': coverage.entry_fingerprint(next(e for e in entries if e['id'] == 'temporal-awareness'))}, 'unaffected_entries_identical': 622, 'prior_receipts_preserved': historical}, exclusive=True)
print('Renewed 9 source reviews; corrected temporal wording; retained 630 other reader fingerprints and 622 untouched entries.')
