"""Create source-review renewals from the independent finite-protocol review."""
import copy, datetime, hashlib, importlib.util, json, pathlib, subprocess

root = pathlib.Path(__file__).resolve().parents[2]
base = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('coverage', root / 'scripts/check-glossary-coverage.py')
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=root, text=True).strip()
assert revision == '35613c237893d0334b9eee7ab48295cfde5d7726'
independent = json.loads((base / 'glossary-independent-review.json').read_text())
assert independent['status'] == 'PASS_RETAIN'
assert independent['reviewed_source_commit'] == revision

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def save(p, obj, exclusive=False):
    with p.open('x' if exclusive else 'w') as f:
        f.write(json.dumps(obj, ensure_ascii=False, indent=2) + '\n')

entries = json.loads((root / m.ENTRY_PATH).read_text())
before = {e['id']: m.entry_fingerprint(e) for e in entries}
reviews = {e['id']: e for e in independent['entries']}
for e in entries:
    if e['id'] not in reviews:
        continue
    finding = reviews[e['id']]
    assert before[e['id']] == finding['reader_fingerprint']
    old = e['review']
    prior = copy.deepcopy(old['receipt'])
    assert sha(root / prior['path']) == prior['sha256']
    previous = json.loads((root / prior['path']).read_text())
    sources = copy.deepcopy(previous['evidence']['sources'])
    for snapshot in finding['renewed_local_snapshots']:
        p = snapshot['path']
        assert sha(root / p) == snapshot['sha256']
        assert subprocess.check_output(['git', 'show', revision + ':' + p], cwd=root) == (root / p).read_bytes()
        source = next((s for s in sources if s['path_or_url'] == p), None)
        if source is None:
            source = {'path_or_url': p}
            sources.append(source)
        source.update(sha256_if_local=snapshot['sha256'], revision_or_access_date='Git revision ' + revision,
                      lines_or_sections=finding['source_locators'], supports=finding['finding'])
    review = {k: copy.deepcopy(old[k]) for k in ('source', 'sources') if k in old}
    review.update(date='2026-10-13', source_revision=revision,
                  scope='Integrator and independent semantic review of finite quantum protocol integration; reader content retained. External access dates inherited, not re-fetched.')
    recorded = copy.deepcopy(e)
    recorded['review'] = copy.deepcopy(review)
    receipt = dict(id=e['id'], author='Codex designated integrator with independent reviewer a1_reflection_map',
                   recorded_at=datetime.datetime.now(datetime.timezone.utc).isoformat(), supersedes_receipt=prior,
                   entry=recorded, evidence=dict(sources=sources, findings=[finding['finding']],
                   disposition='source-reviewed-retained', limits='Local source review only; no apparatus identification, external source authentication or statistical validation.'))
    dest = base / 'glossary' / (e['id'] + '.json')
    dest.parent.mkdir(exist_ok=True)
    save(dest, receipt, exclusive=True)
    e['review'] = dict(**review, schema_version=2, content_sha256=before[e['id']],
                      receipt=dict(path=str(dest.relative_to(root)), sha256=sha(dest)),
                      source_snapshots=[dict(path=s['path_or_url'], sha256=s['sha256_if_local']) for s in sources if not s['path_or_url'].startswith('https://')])
assert {e['id']: m.entry_fingerprint(e) for e in entries} == before
save(root / m.ENTRY_PATH, entries)
coverage_path = root / 'dashboard/src/data/glossary-coverage.json'
coverage = json.loads(coverage_path.read_text())
mapping = independent['coverage_schema']
for path, value in mapping['recommended_source_domains_patch'].items():
    assert set(coverage['source_domains'][path]['terms']) <= set(value['terms'])
    coverage['source_domains'][path] = value
coverage['module_inventory'] = sorted(set(coverage['module_inventory']) | set(mapping['recommended_module_inventory_additions']))
save(coverage_path, coverage)
print('Renewed seven reviews; retained all', len(before), 'reader fingerprints; mapped three new modules.')
