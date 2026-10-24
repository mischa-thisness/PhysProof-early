#!/usr/bin/env python3
"""Compare declaration headers and trust controls with the retained baseline."""
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
PATH = 'PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean'

def uncomment(s):
    out, i, depth = [], 0, 0
    while i < len(s):
        if s.startswith('/-', i):
            depth += 1; i += 2
        elif depth and s.startswith('-/', i):
            depth -= 1; i += 2
        elif depth:
            out.append('\n' if s[i] == '\n' else ' '); i += 1
        elif s.startswith('--', i):
            j = s.find('\n', i); i = len(s) if j < 0 else j
        elif s[i] == '"':
            out.append('""'); i += 1
            while i < len(s):
                if s[i] == '\\': i += 2
                elif s[i] == '"': i += 1; break
                else: i += 1
        else:
            out.append(s[i]); i += 1
    return ''.join(out)

def headers(s):
    starts = list(re.finditer(r'(?m)^(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*'
        r'(?:theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque|axiom|example)\b', s))
    result = []
    for i, m in enumerate(starts):
        end = starts[i+1].start() if i+1 < len(starts) else len(s)
        h = re.split(r':=|\bwhere\b|\n\s*\|', s[m.start():end], maxsplit=1)[0]
        result.append(' '.join(h.split()))
    return result

def computational_declarations(s):
    starts = list(re.finditer(r'(?m)^(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*'
        r'(theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque|axiom|example)\b', s))
    result = {}
    for i, m in enumerate(starts):
        if m.group(1) in ('theorem', 'lemma', 'example', 'axiom'):
            continue
        end = starts[i+1].start() if i+1 < len(starts) else len(s)
        declaration = ' '.join(s[m.start():end].split())
        name = re.match(r'\S+\s+(\S+)', declaration).group(1)
        result[name] = hashlib.sha256(declaration.encode()).hexdigest()
    return result

old = (META / 'ScalarFieldSignDefect.before.lean').read_text()
new = (ROOT / PATH).read_text()
a, b = uncomment(old), uncomment(new)
controls = lambda s: re.findall(r'(?m)^\s*(?:assert_[A-Za-z0-9_]+|set_option|namespace|'
                               r'end|variable|open|import|attribute)\b[^\n]*', s)
tokens = lambda s: {x: len(re.findall(r'\b' + x + r'\b', s))
                   for x in ['sorry', 'admit', 'axiom', 'opaque', 'unsafe', 'partial', 'native_decide']}
result = {'path': PATH, 'declaration_headers': len(headers(a)),
          'headers_textually_unchanged': headers(a) == headers(b),
          'controls_textually_unchanged': controls(a) == controls(b),
          'guard_count': len(re.findall(r'(?m)^assert_', a)),
          'computational_declarations': computational_declarations(a),
          'computational_declarations_unchanged': computational_declarations(a) == computational_declarations(b),
          'tokens_before': tokens(a), 'tokens_after': tokens(b),
          'before_sha256': hashlib.sha256(old.encode()).hexdigest(),
          'after_sha256': hashlib.sha256(new.encode()).hexdigest(),
          'scope': 'Lexical preservation audit plus manual proof-diff review; '
                   'not a substitute for target compilation or kernel replay.'}
(META / 'preservation.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(result, indent=2))
assert result['headers_textually_unchanged'] and result['controls_textually_unchanged']
assert result['tokens_before'] == result['tokens_after']

assert result['computational_declarations_unchanged']
