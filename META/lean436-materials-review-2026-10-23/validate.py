#!/usr/bin/env python3
"""Validate a scoped source review; does not certify Lean proofs or publication."""
from pathlib import Path
from html.parser import HTMLParser
from unittest.mock import patch
import ast, hashlib, json, re, subprocess, sys
ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
BASE = '3d2b506fc8e7c8040150e55483bb263f3e513832'
PAPER = ROOT / 'Papers/materials-technology'
sys.path.insert(0, str(ROOT / 'scripts'))
from _lean_comments import strip_comments_and_strings
from _lean_decl_re import decl_re

def git_blob(path, rev=BASE):
    return subprocess.check_output(['git', 'show', rev + ':' + path], cwd=ROOT)

def headers(text):
    code = strip_comments_and_strings(text)
    matches = list(decl_re(multiline=True).finditer(code))
    result = []
    for i, m in enumerate(matches):
        stop = matches[i + 1].start() if i + 1 < len(matches) else len(code)
        header = code[m.start():stop].split(':=', 1)[0].split('\n  |', 1)[0].split(' where', 1)[0]
        result.append((m['kind'], m['name'], ' '.join(header.split())))
    return result

inventory = json.loads((META / 'anchor-inventory.json').read_text())
old_audit = json.loads(git_blob('Papers/materials-technology/claim-audit.json'))
for row in inventory:
    current = (ROOT / row['file']).read_bytes()
    assert hashlib.sha256(current).hexdigest() == row['current_sha256']
    assert current == git_blob(row['file']), row['file']
    if row['role'] == 'numerical_transcription':
        assert row['current_sha256'] == old_audit['chsh_source_hashes'][row['file']]
        continue
    old = git_blob(row['file'], row['prior_review_revision']).decode()
    assert hashlib.sha256(old.encode()).hexdigest() == row['prior_sha256']
    assert headers(old) == headers(current.decode()), row['file']
    for prefix in ('import ', 'set_option ', 'assert_'):
        assert [x for x in old.splitlines() if x.startswith(prefix)] == [x for x in current.decode().splitlines() if x.startswith(prefix)]
    for token in ('sorry', 'admit', 'axiom', 'native_decide', 'unsafe'):
        pattern = r'\b' + token + r'\b'
        assert len(re.findall(pattern, strip_comments_and_strings(old))) == len(re.findall(pattern, strip_comments_and_strings(current.decode())))

for name in ('content.json', 'template.html'):
    assert (PAPER / name).read_bytes() == git_blob('Papers/materials-technology/' + name)
source = (PAPER / 'build.py').read_text()
compile(source, str(PAPER / 'build.py'), 'exec')
outputs = ['index.html', 'paper.md', 'claim-audit.json']
before = {n: hashlib.sha256((PAPER / n).read_bytes()).hexdigest() for n in outputs}
subprocess.run([sys.executable, str(PAPER / 'build.py')], cwd=ROOT, check=True)
after = {n: hashlib.sha256((PAPER / n).read_bytes()).hexdigest() for n in outputs}
assert before == after, 'Generator is not deterministic'
audit = json.loads((PAPER / 'claim-audit.json').read_text())
for key in ('title', 'reviewed', 'source_revision', 'source_reviews', 'scope', 'chsh', 'chsh_source_hashes'):
    assert audit[key] == old_audit[key], key
for old, new in zip(old_audit['cases'], audit['cases'], strict=True):
    assert {k: v for k, v in old.items() if k not in ('anchor', 'support')} == {k: v for k, v in new.items() if k not in ('anchor', 'support')}
    for a, b in zip([old['anchor']] + old['support'], [new['anchor']] + new['support'], strict=True):
        assert (a['file'], a['declaration']) == (b['file'], b['declaration'])
assert len(audit['cases']) == 6 and len(audit['chsh']) == 10
assert len(audit['source_review_updates']) == 3

# Simulate source drift only in memory; never edit unowned Lean inputs.
read_text = Path.read_text
rejected = []
for row in inventory:
    if row['role'] != 'anchor_or_support':
        continue
    target = ROOT / row['file']
    def drift(path, *args, **kwargs):
        value = read_text(path, *args, **kwargs)
        return value + '\n-- review freshness mutation\n' if path == target else value
    try:
        with patch.object(Path, 'read_text', drift):
            exec(compile(source, str(PAPER / 'build.py'), 'exec'), {'__file__': str(PAPER / 'build.py')})
    except ValueError as error:
        assert str(error) == 'Reviewed source changed: ' + row['file'], str(error)
        rejected.append(row['file'])
    else:
        raise AssertionError('Unreviewed source accepted: ' + row['file'])
assert {n: hashlib.sha256((PAPER / n).read_bytes()).hexdigest() for n in outputs} == after

class Page(HTMLParser):
    def __init__(self):
        super().__init__(); self.scripts=[]; self.script=None; self.cards=0
    def handle_starttag(self, tag, attrs):
        attrs=dict(attrs)
        if tag == 'article' and attrs.get('class') == 'mp-card': self.cards += 1
        if tag == 'script': self.script=[]
    def handle_data(self, value):
        if self.script is not None: self.script.append(value)
    def handle_endtag(self, tag):
        if tag == 'script' and self.script is not None:
            self.scripts.append(''.join(self.script)); self.script=None
page=Page(); page.feed((PAPER/'index.html').read_text()); page.close()
old_page=Page(); old_page.feed(git_blob('Papers/materials-technology/index.html').decode())
assert page.cards == 6
assert page.scripts == old_page.scripts, 'Interactive laboratory JavaScript changed'
for script in page.scripts:
    subprocess.run(['node', '--check'], input=script, text=True, capture_output=True, check=True)
assert '<!--SOURCE_' not in (PAPER/'index.html').read_text()
result={'source_commit':BASE,'signature_status':subprocess.check_output(['git','log','-1','--format=%G?',BASE],cwd=ROOT,text=True).strip(),'source_files_reviewed':len(inventory),'anchor_support_files':11,'unchanged_numerical_transcription_files':3,'changed_anchor_files':3,'changed_file_headers_preserved':sum(r.get('declaration_headers_preserved',0) for r in inventory),'original_review_metadata_preserved':True,'application_claims_preserved':True,'source_drift_rejected_for_all_anchor_support_files':rejected,'generated_outputs_sha256':after,'inline_script_count':len(page.scripts),'inline_scripts_byte_identical_and_node_syntax_pass':True,'cards':page.cards,'chsh_records':len(audit['chsh']),'scope':'Source and generator checks only; no fresh Lean build, independent kernel replay, dashboard browser smoke or publication.'}
(META/'validation.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
