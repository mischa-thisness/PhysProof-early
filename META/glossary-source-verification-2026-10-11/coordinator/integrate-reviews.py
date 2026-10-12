"""Apply exact merged worker receipts after their submissions were reviewed.

Usage: python3 .../integrate-reviews.py --receipts submissions.json
The JSON maps math/physics/project to their reviewed 40-character commit tips.
It must be supplied by the coordinator after normal signed branch integration.
"""
import argparse
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
BASELINE = '4aa3d046db74ae1f0c6d377a11b331bb6dac66e4'
SOURCE = ROOT / 'dashboard/src/data/glossary-entries.json'
spec = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
cov = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cov)


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT)


def integrate(tips):
    groups = {'math': {'sec-math', 'sec-phys-found', 'sec-extended'},
              'physics': {'sec-physics', 'sec-infocs'},
              'project': {'sec-vocab', 'sec-lean', 'sec-data', 'sec-ops', 'sec-graph'}}
    baseline = json.loads(git('show', BASELINE + ':dashboard/src/data/glossary-entries.json'))
    current = json.loads(SOURCE.read_text())
    by_id = {e['id']: e for e in current}
    report = {'baseline': BASELINE, 'workers': {}, 'changes': [],
              'limits': 'Receipt identity checks support, but do not substitute for, authored source review. No kernel replay or empirical replication is implied.'}
    assert set(tips) == set(groups), 'Require all three explicitly accepted submissions'
    for group, categories in groups.items():
        tip = tips[group]
        assert isinstance(tip, str) and re.fullmatch('[0-9a-f]{40}', tip), (group, 'exact submitted commit required')
        subprocess.run(['git', 'merge-base', '--is-ancestor', tip, 'HEAD'], cwd=ROOT, check=True)
        prefix = f'META/glossary-source-verification-2026-10-11/batches/{group}/entries/'
        files = git('ls-tree', '-r', '--name-only', tip, '--', prefix).decode().splitlines()
        expected = {e['id'] for e in baseline if e['category']['id'] in categories and not e.get('review')}
        receipts = {}
        for file in files:
            if not file.endswith('.json'): continue
            raw = git('show', tip + ':' + file)
            assert (ROOT / file).read_bytes() == raw, ('merged receipt differs', file)
            receipt = json.loads(raw)
            id = receipt['id']
            assert id in expected and id not in receipts, ('unexpected or duplicate entry', id)
            e = copy.deepcopy(receipt['entry'])
            assert e['id'] == id, ('ID mismatch', file)
            assert e['category']['id'] in categories, ('category drift', id)
            evidence = receipt['evidence']
            assert evidence['findings'] and evidence['disposition'] and evidence['sources'], ('missing authored reasoning', id)
            r = e.get('review')
            assert r, ('unresolved source review', id)
            snapshots = []
            for source in evidence['sources']:
                path = source['path_or_url']
                assert source.get('supports') and source.get('lines_or_sections'), ('missing source scope', id, path)
                if path.startswith('https://'): continue
                assert cov.safe_source(ROOT, path) and (ROOT / path).is_file(), ('missing local source', id, path)
                digest = source.get('sha256_if_local')
                assert isinstance(digest, str) and re.fullmatch('[0-9a-f]{64}', digest), ('missing inspected source hash', id, path)
                snapshots.append({'path': path, 'sha256': digest})
            r.update(schema_version=2, content_sha256=cov.entry_fingerprint(e),
                     receipt={'path': file, 'sha256': hashlib.sha256(raw).hexdigest()},
                     source_snapshots=list({s['path']: s for s in snapshots}.values()))
            fresh = cov.review_freshness(e, ROOT)
            assert not fresh['errors'] and not fresh['stale'], (id, fresh)
            receipts[id] = e
            report['changes'].append({'id': id, 'receipt': file,
                                      'wording_changed': by_id[id]['html'] != e['html'],
                                      'match_forms_changed': by_id[id]['match_terms'] != e['match_terms']})
        assert set(receipts) == expected, (group, 'missing reviews', sorted(expected - set(receipts)))
        by_id.update(receipts)
        report['workers'][group] = {'submission': tip, 'entries': len(receipts)}
    result = [by_id[e['id']] for e in current]
    audit = cov.audit_entries(result, ROOT)
    assert not audit['errors'], audit['errors']
    assert not audit['pending_source_verification'], audit['pending_source_verification']
    report['total_entries'] = len(result)
    report['evidence_bound_reviews'] = audit['evidence_bound_reviews']
    SOURCE.write_text(json.dumps(result, indent=2, ensure_ascii=False) + '\n')
    report['source_sha256'] = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
    (OUT / 'integration-review.json').write_text(json.dumps(report, indent=2, ensure_ascii=False) + '\n')
    print('Integrated', sum(r['entries'] for r in report['workers'].values()), 'reviews;', len(result), 'total evidence-bound entries')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--receipts', required=True, type=Path)
    args = parser.parse_args()
    integrate(json.loads(args.receipts.read_text()))
