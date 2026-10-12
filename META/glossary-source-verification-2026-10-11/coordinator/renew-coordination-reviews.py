"""Record a reviewed policy delta without rewriting the original audit receipts."""
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent / 'renewals' / 'coordination-policy'
SOURCE = ROOT / 'dashboard/src/data/glossary-entries.json'
spec = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
cov = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cov)
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
entries = json.loads(SOURCE.read_text())
targets = {'session', 'autonomy-levels', 'coordination-integrator', 'path-claim', 'verified-handoff'}
OUT.mkdir(parents=True, exist_ok=True)
for entry in entries:
    if entry['id'] not in targets:
        continue
    old_review = copy.deepcopy(entry['review'])
    original = ROOT / old_review['receipt']['path']
    assert hashlib.sha256(original.read_bytes()).hexdigest() == old_review['receipt']['sha256']
    prior = json.loads(original.read_text())
    # The only changed evidence is the seven-line seat-policy addition, read
    # alongside Roles and scope and Shared registry in the merged manual.
    for snapshot in old_review['source_snapshots']:
        if snapshot['path'] != 'docs/COORDINATION.md':
            assert hashlib.sha256((ROOT / snapshot['path']).read_bytes()).hexdigest() == snapshot['sha256']
    if entry['id'] == 'coordination-integrator':
        entry['html'] = entry['html'].replace(
            '<p class="entry-scope">A worker’s task authorization',
            '<p class="entry-scope">Under the 2026-10-11 seat policy, the active autonomous loop holds this role; while it is stopped, the Claude thread assigned in the project thread holds it. Restarting the loop returns the role to the loop. A worker’s task authorization')
    review = entry['review']
    for key in ('schema_version', 'receipt', 'content_sha256', 'source_snapshots'):
        review.pop(key, None)
    review['source_revision'] = revision
    evidence = copy.deepcopy(prior['evidence'])
    evidence['previous_receipt'] = old_review['receipt']
    evidence['disposition'] = 'source-review-renewed-after-policy-delta'
    evidence['findings'] = (
        'Compared docs/COORDINATION.md before and after main commit 1b243a507. '
        'The added Roles and scope paragraph assigns the integrator role to the active '
        'loop, or while stopped to one explicitly assigned Claude project thread; '
        'restart returns it to the loop. It does not change worker scope, session '
        'assignment, registry fencing or handoff guarantees. Re-read the surrounding '
        'Roles and scope and Shared registry sections. All other cited source bytes '
        'match the previously authored receipt. The project-integrator entry now '
        'states the dated seat policy; the other four definitions remain supported.')
    for source in evidence['sources']:
        path = source['path_or_url']
        if not path.startswith('https://'):
            source['sha256_if_local'] = hashlib.sha256((ROOT / path).read_bytes()).hexdigest()
            source['revision_or_access_date'] = 'Git revision ' + revision
        if path == 'docs/COORDINATION.md':
            source['lines_or_sections'] = 'Roles and scope, lines 18–54; Shared registry and handoff, lines 83–144'
            source['supports'] = evidence['findings']
    receipt = {'id': entry['id'], 'entry': copy.deepcopy(entry), 'evidence': evidence}
    path = OUT / (entry['id'] + '.json')
    assert not path.exists(), 'Keep completed review receipts append-only'
    path.write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + '\n')
    review.update(schema_version=2, content_sha256=cov.entry_fingerprint(entry),
                  receipt={'path': path.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()},
                  source_snapshots=[{'path': s['path_or_url'], 'sha256': s['sha256_if_local']}
                                    for s in evidence['sources'] if not s['path_or_url'].startswith('https://')])
    assert not cov.review_freshness(entry, ROOT)['stale']
SOURCE.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + '\n')
print('Renewed five policy-dependent source reviews; original receipts preserved.')
