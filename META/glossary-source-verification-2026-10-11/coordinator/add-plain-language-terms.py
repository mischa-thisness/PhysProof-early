"""Add the missing PLG vocabulary after independent source review."""
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent / 'additions'
SOURCE = ROOT / 'dashboard/src/data/glossary-entries.json'
spec = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
cov = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cov)
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
entries = json.loads(SOURCE.read_text())
sources = [
    {'path_or_url': 'docs/PLAIN-LANGUAGE-PROTOCOL.md', 'sha256_if_local': '1703465495f48e991a5f2cb8246694594cc0d80a2c50a079092d02b967abe25a',
     'lines_or_sections': '16–51: PLG fields and confidence bands; 53–74: surface formats',
     'supports': 'Authored analogy assessment and its distinction from proof status; low ratings require a limitation.'},
    {'path_or_url': 'scripts/plg_lib.py', 'sha256_if_local': '9912c4e57093f445f564b35ad109a896476080c9997d146980c1231358ce8dd6',
     'lines_or_sections': '46–62: bands; 95–132: validate_plg; 159–224: parsers',
     'supports': 'The validator checks disclosure fields and numeric conversion, not whether the metaphor is scientifically faithful.'},
]
for source in sources:
    assert hashlib.sha256((ROOT / source['path_or_url']).read_bytes()).hexdigest() == source['sha256_if_local']
    source['revision_or_access_date'] = 'Git revision ' + revision
rows = [
    ('plain-language-gloss', 'Plain-language gloss (PLG)', ['plain-language gloss', 'plain-language glosses', 'plain language gloss', 'plain language glosses', 'PLG'],
     'A plain-language gloss (PLG) is the project’s intuitive explanation of a technical result, using an analogy or metaphor together with a rating of its fidelity and, when required, an explanation of where it breaks down.',
     'PLGs are used in journals, heartbeats, selected proof emissions and node explanations. The contract requires text and a rating on a 0–100 scale; ratings below 60 require a breakdown clause. Passing the shared validator checks disclosure fields, not semantic fidelity, proof validity or empirical accuracy.',
     'A sketch beside a technical diagram can help a reader recognize its intended relationships; its annotation must also name the places where the sketch stops matching.'),
    ('analogy-fidelity', 'Analogy fidelity', ['analogy fidelity', 'analogy confidence', 'metaphor fidelity', 'metaphor confidence', 'PLG confidence'],
     'Analogy fidelity is an authored assessment of how closely an explanatory metaphor preserves the mathematical or physical relationships it represents. A PLG records this assessment on a 0–100 scale.',
     'The project bands are structurally faithful (90–100), good intuition (60–89), evocative but lossy (30–59) and loose mnemonic (0–29). A score below 60 requires a stated limitation. The number is not a calibrated probability, a file-confidence rating or evidence that the associated theorem is proved. A faithful analogy can describe an open problem; a proved theorem can have a weak analogy.',
     'A subway map can preserve connections while distorting distances. The useful comparison and its distortion should both be stated; the rating does not check the railway itself.'),
]
OUT.mkdir(exist_ok=True)
for id, title, forms, definition, scope, intuition in rows:
    assert id not in {e['id'] for e in entries}
    e = {'id': id, 'title': title, 'category': {'id': 'sec-ops', 'title': 'Autopilot & operations'},
         'aliases': forms, 'match_terms': forms,
         'html': f'<p class="entry-definition">{definition}</p>\n<p class="entry-scope">{scope}</p>\n<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">{intuition}</p></div></details><!--/P-->\n<p>Sources: <code>docs/PLAIN-LANGUAGE-PROTOCOL.md</code> and <code>scripts/plg_lib.py</code>.</p>',
         'review': {'date': '2026-10-11', 'source_revision': revision, 'source': sources[0]['path_or_url'], 'sources': [sources[1]['path_or_url']],
                    'scope': 'Direct manual and validator comparison by independent project reviewer and coordinator. Disclosure validation is distinct from scientific evaluation.'},
         'editorial_review': {'date': '2026-10-11', 'scope': 'Definition, distinctions, example fidelity and precise prose forms.'},
         'source_references': [s['path_or_url'] for s in sources]}
    receipt = {'id': id, 'entry': copy.deepcopy(e), 'evidence': {'disposition': 'new-source-reviewed-concept', 'sources': sources,
        'reviewers': ['Independent project/glossary reviewer (read-only)', 'Codex glossary coordinator'],
        'findings': 'The previous protocol mapping named file confidence, which measures a different thing. PLG and analogy fidelity need their own definitions. The validator accepts high-rated non-metaphorical text, so a passing structural gate does not establish the analogy’s semantic quality. Bare confidence, fidelity and plain language remain excluded from automatic matching.'}}
    path = OUT / (id + '.json')
    assert not path.exists()
    path.write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + '\n')
    e['review'].update(schema_version=2, content_sha256=cov.entry_fingerprint(e),
        receipt={'path': path.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()},
        source_snapshots=[{'path': s['path_or_url'], 'sha256': s['sha256_if_local']} for s in sources])
    fresh = cov.review_freshness(e)
    assert not fresh['errors'] and not fresh['stale'], fresh
    entries.append(e)
SOURCE.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + '\n')
print('Added source-reviewed PLG and analogy-fidelity entries.')
