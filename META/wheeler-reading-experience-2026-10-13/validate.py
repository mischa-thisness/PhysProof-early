#!/usr/bin/env python3
"""Scoped regression checks for the Wheeler reading edition; run from repo root."""
import hashlib
import html
from html.parser import HTMLParser
import json
from pathlib import Path
import re
import subprocess

BASE = 'f965fdf8438e21d9178a0a6d2ea298c49b904fdf'
source = Path('Wheeler-UniverseAsComputer.html').read_text()
original = subprocess.check_output(['git', 'show', BASE + ':Wheeler-UniverseAsComputer.html'], text=True)
pattern = r'<code class="lean">(.*?)</code>'
snippets = [html.unescape(s) for s in re.findall(pattern, source, re.S)]
assert len(snippets) == 7
assert snippets == [html.unescape(s) for s in re.findall(pattern, original, re.S)], 'Lean snippet changed'

class Audit(HTMLParser):
    def __init__(self):
        super().__init__(); self.ids=[]; self.fragments=[]; self.status=[]
    def handle_starttag(self, tag, attrs):
        a=dict(attrs)
        if 'id' in a: self.ids.append(a['id'])
        if a.get('href','').startswith('#'): self.fragments.append(a['href'][1:])
        if tag=='td' and 'st' in a.get('class','').split():
            self.status.extend(x for x in a['class'].split() if x != 'st')
audit=Audit(); audit.feed(source)
assert len(audit.ids)==len(set(audit.ids)), 'Duplicate HTML ids'
assert set(audit.fragments)<=set(audit.ids), 'Missing fragment target'
counts={s:audit.status.count(s) for s in ['hk','rc','so','ph']}
assert counts=={'hk':17,'rc':9,'so':11,'ph':11},counts
bundle=Path('dashboard/src/assets/wheeler-essay.js').read_text()
assert json.loads(bundle.split('export const WHEELER_ESSAY_HTML = ',1)[1].rstrip().removesuffix(';'))==source
scripts=re.findall(r'<script(?:\s[^>]*)?>(.*?)</script>', source, re.S)
for script in scripts:
    subprocess.run(['node','-e',"new (require('node:vm').Script)(require('node:fs').readFileSync(0,'utf8'))"],input=script,text=True,check=True)

# Exercise the actual page functions against independently specified Rule 110 cases.
behavior=next(s for s in scripts if 'function nextRow' in s)
functions=behavior[behavior.index('  function seedRow'):behavior.index('  function paintCA')]
cases="""
const assert=require('node:assert/strict');
assert.deepEqual(nextRow([0,0,0,1,0,0,0]),[0,0,1,1,0,0,0]);
assert.deepEqual(nextRow([0,0,1,1,0,0,0]),[0,1,1,1,0,0,0]);
assert.deepEqual(nextRow([0,1,1,1,0,0,0]),[1,1,0,1,0,0,0]);
assert.deepEqual(nextRow([1,0,0,0,0]),[1,0,0,0,1]); // periodic boundary
assert.deepEqual(nextRow([1,1,1,1,1]),[0,0,0,0,0]);
assert.deepEqual(nextRow([0,0,0,0,0]),[0,0,0,0,0]);
assert.deepEqual(seedRow('scattered',128),seedRow('scattered',128));
"""
subprocess.run(['node'],input=functions+cases,text=True,check=True)
print(json.dumps({'result':'pass','base':BASE,'unchanged_Lean_snippets':len(snippets),'catalogue_rows':len(audit.status),'status_counts':counts,'unique_ids':len(audit.ids),'fragment_links_resolve':len(audit.fragments),'inline_scripts_parse':len(scripts),'bundled_source_matches':True,'rule_110_cases':'pass (three generations, wraparound, uniform states, reproducible seed)','source_sha256':hashlib.sha256(source.encode()).hexdigest()},indent=2))
