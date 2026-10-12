"""Keep generic confidence scores from opening the file-quality definition."""
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent / 'renewals' / 'confidence-matching'
SOURCE = ROOT / 'dashboard/src/data/glossary-entries.json'
spec = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
cov = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cov)
entries = json.loads(SOURCE.read_text())
entry = next(e for e in entries if e['id'] == 'confidence')
old = copy.deepcopy(entry['review'])
assert '/batches/project/' in old['receipt']['path'], 'Apply the reviewed worker submission first'
prior_path = ROOT / old['receipt']['path']
assert hashlib.sha256(prior_path.read_bytes()).hexdigest() == old['receipt']['sha256']
prior = json.loads(prior_path.read_text())
assert cov.entry_fingerprint(entry) == cov.entry_fingerprint(prior['entry'])
entry['match_terms'].remove('confidence score')
entry['aliases'] = list(dict.fromkeys(entry['aliases'] + ['confidence score']))
review = entry['review']
for key in ('schema_version', 'receipt', 'content_sha256', 'source_snapshots'):
    review.pop(key, None)
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
review.update(source_revision=revision, sources=['docs/PLAIN-LANGUAGE-PROTOCOL.md'],
              scope='Definition retained after comparison with PROTOCOLS File Confidence Rating. Generic confidence-score matching removed because PLG analogy fidelity is a distinct score.')
evidence = copy.deepcopy(prior['evidence'])
evidence.update(disposition='source-reviewed', previous_receipt=old['receipt'],
    findings='PROTOCOLS File Confidence Rating describes an authored eight-axis file assessment, while the plain-language protocol describes a different authored analogy rating. The generic phrase confidence score cannot safely select the file definition without context. Retain it as a search alias only; file confidence remains the automatic phrase. Definition and scope are unchanged.')
for source in evidence['sources']:
    assert hashlib.sha256((ROOT / source['path_or_url']).read_bytes()).hexdigest() == source['sha256_if_local']
    source['revision_or_access_date'] = 'Git revision ' + revision
evidence['sources'].append({'path_or_url': 'docs/PLAIN-LANGUAGE-PROTOCOL.md',
    'sha256_if_local': hashlib.sha256((ROOT / 'docs/PLAIN-LANGUAGE-PROTOCOL.md').read_bytes()).hexdigest(),
    'revision_or_access_date': 'Git revision ' + revision, 'lines_or_sections': '16–51: The unit and confidence scale',
    'supports': 'The same generic score phrase can refer to analogy quality rather than file quality.'})
OUT.mkdir(parents=True, exist_ok=True)
path = OUT / 'confidence.json'
assert not path.exists()
path.write_text(json.dumps({'id': entry['id'], 'entry': copy.deepcopy(entry), 'evidence': evidence}, indent=2, ensure_ascii=False) + '\n')
review.update(schema_version=2, content_sha256=cov.entry_fingerprint(entry),
    receipt={'path': path.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()},
    source_snapshots=[{'path': s['path_or_url'], 'sha256': s['sha256_if_local']} for s in evidence['sources']])
fresh = cov.review_freshness(entry)
assert not fresh['errors'] and not fresh['stale'], fresh
SOURCE.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + '\n')
print('Generic confidence score remains searchable; automatic matching requires file confidence.')
