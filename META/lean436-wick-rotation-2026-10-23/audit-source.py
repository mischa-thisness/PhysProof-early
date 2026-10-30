#!/usr/bin/env python3
"""Reproduce the source-preservation receipt; this is not a Lean proof checker."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
BASE = 'f040cd0d240adde98bf16cb9a00ff8dced2fda2e'
sys.path.insert(0, str(ROOT / 'scripts'))
from _lean_comments import strip_comments_and_strings
from _lean_decl_re import decl_re


def census(source):
    code = strip_comments_and_strings(source)
    matches = list(decl_re(multiline=True).finditer(code))
    headers, computational = [], {}
    for i, match in enumerate(matches):
        stop = matches[i + 1].start() if i + 1 < len(matches) else len(code)
        segment = code[match.start():stop]
        header = segment.split(':=', 1)[0].split('\n  |', 1)[0].split(' where', 1)[0]
        headers.append((match['kind'], match['name'], ' '.join(header.split())))
        if match['kind'] not in ('theorem', 'lemma'):
            computational[match['name']] = ' '.join(segment.split())
    return {
        'headers': headers,
        'computational': computational,
        'guards': re.findall(r'^\s*(assert_(?:pure_kernel|no_sorry)[^\n]*)', code, re.M),
        'options': re.findall(r'^\s*(set_option[^\n]*)', code, re.M),
        'tokens': {t: len(re.findall(r'\b' + t + r'\b', code))
                   for t in ('sorry', 'admit', 'axiom', 'native_decide', 'unsafe')},
    }


records = []
for target in json.loads((META / 'targets.json').read_text()):
    path = target.replace('.', '/') + '.lean'
    original = subprocess.check_output(['git', 'show', BASE + ':' + path], cwd=ROOT, text=True)
    current = (ROOT / path).read_text()
    normalized = current
    for name in ('gapCell', 'gapCellB'):
        added = 'private noncomputable def ' + name + ' ('
        prior = 'private def ' + name + ' ('
        assert current.count(added) == 1 and original.count(prior) == 1
        normalized = normalized.replace(added, prior)
    assert original == normalized, 'Unexpected change beyond the two allowed compile annotations'
    before, after = census(original), census(normalized)
    for key in before:
        assert before[key] == after[key], (path, key)
    records.append({
        'path': path,
        'sha256': hashlib.sha256(current.encode()).hexdigest(),
        'declaration_headers_preserved': len(before['headers']),
        'computational_declarations_preserved': len(before['computational']),
        'assert_pure_kernel_preserved': sum(x.startswith('assert_pure_kernel') for x in before['guards']),
        'assert_no_sorry_preserved': sum(x.startswith('assert_no_sorry') for x in before['guards']),
        'option_lines_preserved': before['options'],
        'code_tokens_baseline_and_final': before['tokens'],
    })
receipt = {
    'review': 'Owner source-diff review plus repository nested comment/string stripper and canonical named-declaration matcher. After removing only the two explicitly allowed new noncomputable annotations, the entire source is byte-for-byte identical to the base. Headers, complete declaration bodies, guards and options are therefore preserved. The only source changes add noncomputable to the two private gap-cell definitions; all declaration bodies and mathematical types remain byte-for-byte unchanged.',
    'base': BASE,
    'files': records,
}
(META / 'source-preservation.json').write_text(json.dumps(receipt, indent=2) + '\n')
print(json.dumps({'declarations': sum(x['declaration_headers_preserved'] for x in records),
                  'guards': sum(x['assert_pure_kernel_preserved'] + x['assert_no_sorry_preserved'] for x in records),
                  'computational_declarations': sum(x['computational_declarations_preserved'] for x in records),
                  'all_forbidden_code_tokens_zero': all(not any(x['code_tokens_baseline_and_final'].values()) for x in records)}))
