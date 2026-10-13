"""Append precise document locators and the reviewed Omnibus source renewal."""
import copy, datetime, hashlib, importlib.util, json, pathlib
root = pathlib.Path(__file__).resolve().parents[2]
base = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('coverage', root / 'scripts/check-glossary-coverage.py')
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
review = json.loads((base / 'glossary-renewal-supplemental-review.json').read_text())
entries = json.loads((root / m.ENTRY_PATH).read_text())
before = {e['id']: m.entry_fingerprint(e) for e in entries}
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
for e in entries:
    if e['id'] not in review['affected_receipt_ids'] + ['validation-omnibus']: continue
    prior = copy.deepcopy(e['review']['receipt'])
    assert sha(root / prior['path']) == prior['sha256']
    receipt = json.loads((root / prior['path']).read_text())
    receipt['supersedes_receipt'] = prior
    receipt['recorded_at'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    receipt['author'] = 'Codex designated integrator with independent reviewer a1_reflection_map'
    if e['id'] == 'validation-omnibus':
        finding = review['omnibus']
        assert before[e['id']] == finding['reader_fingerprint']
        for s in receipt['evidence']['sources']:
            p = s['path_or_url']
            if p == finding['source']['path']:
                assert sha(root / p) == finding['source']['sha256']
                s.update(sha256_if_local=finding['source']['sha256'], revision_or_access_date='Git revision ' + finding['source_revision'], lines_or_sections=finding['source_locators'], supports=finding['finding'])
        r = {k: copy.deepcopy(v) for k, v in e['review'].items() if k not in ('receipt','source_snapshots','content_sha256','schema_version')}
        r.update(date='2026-10-13', source_revision=finding['source_revision'], scope='Independent review of generated source-location changes only; no logical statements changed.')
        receipt['entry'] = copy.deepcopy(e)
        receipt['entry']['review'] = r
        receipt['evidence']['findings'] = [finding['finding']]
        receipt['evidence']['disposition'] = 'source-reviewed-retained'
    else:
        r = copy.deepcopy(receipt['entry']['review'])
        for correction in review['required_corrections']:
            if correction['id'] != e['id']: continue
            s = next(s for s in receipt['evidence']['sources'] if s['path_or_url'] == correction['path_or_url'])
            s.update({k: correction[k] for k in ('lines_or_sections','supports')})
        receipt['evidence']['findings'].append('Supporting document locators corrected to their own sections; earlier prepared receipt preserved.')
    dest = base / 'glossary' / (e['id'] + '-final.json')
    with dest.open('x') as f: f.write(json.dumps(receipt, ensure_ascii=False, indent=2) + '\n')
    e['review'] = dict(**r, schema_version=2, content_sha256=before[e['id']], receipt=dict(path=str(dest.relative_to(root)),sha256=sha(dest)), source_snapshots=[dict(path=s['path_or_url'],sha256=s['sha256_if_local']) for s in receipt['evidence']['sources'] if not s['path_or_url'].startswith('https://')])
assert {e['id']: m.entry_fingerprint(e) for e in entries} == before
(root / m.ENTRY_PATH).write_text(json.dumps(entries,ensure_ascii=False,indent=2)+'\n')
print('Three locator corrections and Omnibus renewal appended; all631 fingerprints retained.')
