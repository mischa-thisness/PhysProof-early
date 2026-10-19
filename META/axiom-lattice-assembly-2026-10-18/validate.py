#!/usr/bin/env python3
"""Check statement preservation and bind local proof evidence to source bytes."""
from pathlib import Path
import datetime
import hashlib
import json
import re
import subprocess

out = Path(__file__).resolve().parent
root = out.parent.parent
source_path = Path('PhysProof/Targets/SpectralGapUndecidability.lean')
source = (root / source_path).read_text()
base_sha = '3aecebab5513f1cbebc199eb30ebd2efe37c6e10'
base = subprocess.check_output(['git', 'show', f'{base_sha}:{source_path}'], cwd=root, text=True)


def strip_comments(s):
    result = []
    i = depth = 0
    quoted = False
    while i < len(s):
        if depth:
            if s.startswith('/-', i):
                depth += 1
                i += 2
            elif s.startswith('-/', i):
                depth -= 1
                i += 2
            else:
                i += 1
        elif quoted:
            result.append(s[i])
            if s[i] == '\\' and i + 1 < len(s):
                result.append(s[i + 1])
                i += 2
                continue
            if s[i] == '"':
                quoted = False
            i += 1
        elif s.startswith('/-', i):
            depth = 1
            i += 2
            result.append(' ')
        elif s.startswith('--', i):
            end = s.find('\n', i)
            i = len(s) if end < 0 else end
            result.append(' ')
        else:
            if s[i] == '"':
                quoted = True
            result.append(s[i])
            i += 1
    return ''.join(result)


def normalize(s):
    return re.sub(r'\s+', ' ', strip_comments(re.sub(r'^import .*\n', '', s, flags=re.M))).strip()


old_prefix = base.split('/-- **Mathlib debt axiom (session 239):**')[0]
new_prefix = source.split('/-! ## Effective denominator clearing')[0]
assert normalize(old_prefix) == normalize(new_prefix)
old_type = base.split('private axiom finite_lattice_gap_decidable_axiom', 1)[1].split('\n\ntheorem finite_lattice_gap_decidable', 1)[0]
new_type = source.split('private theorem finite_lattice_gap_decidable_axiom', 1)[1].split(':=', 1)[0]
assert normalize(old_type) == normalize(new_type)
owned = {}
preexisting = {}
for path in out.glob('detect-*.json'):
    hits = []

    def walk(value):
        if isinstance(value, dict):
            if value.get('file') == str(source_path):
                hits.append(value)
            for item in value.values():
                walk(item)
        elif isinstance(value, list):
            for item in value:
                walk(item)

    walk(json.loads(path.read_text()))
    owned[path.stem] = [h for h in hits if int(h.get('line', 0)) >= 1152]
    preexisting[path.stem] = [h for h in hits if int(h.get('line', 0)) < 1152]
assert all(not findings for findings in owned.values()), owned
log = out / 'build19.log'
text = log.read_text()
assert 'Build completed successfully (3374 jobs).' in text
assert "'PhysProof.finite_lattice_gap_decidable' depends on axioms: [propext, Classical.choice, Quot.sound]" in text
warnings = [line for line in text.splitlines() if (match := re.match(r'warning: PhysProof/Targets/SpectralGapUndecidability.lean:(\d+):', line)) and int(match[1]) >= 1152]
assert not warnings, warnings
result = {
    'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'author': 'Codex exact lattice assembly worker',
    'source': str(source_path),
    'source_sha256': hashlib.sha256((root / source_path).read_bytes()).hexdigest(),
    'base': base_sha,
    'original_statement_preserved': True,
    'all_original_preexisting_executable_code_preserved': True,
    'method': 'Nested-comment-aware prefix comparison excluding imports/whitespace; exact private binders and conclusion checked separately.',
    'build': str(log.relative_to(root)),
    'build_sha256': hashlib.sha256(log.read_bytes()).hexdigest(),
    'jobs': 3374,
    'exit_code': 0,
    'strict_kernel_guards': len(re.findall(r'^assert_pure_kernel ', source, re.M)),
    'public_transitive_axioms': ['propext', 'Classical.choice', 'Quot.sound'],
    'owned_warnings': 0,
    'owned_honesty_findings': owned,
    'preexisting_findings_preserved': preexisting,
    'retirements': ['finite_lattice_gap_decidable_axiom'],
    'limitations': ['Fixed finite-L decision, not a uniform thermodynamic gap or a practical runtime bound', 'Targeted local build, not combined full build or independent clean replay', 'No main integration/publication; Gemini remains integrator'],
}
(out / 'validation.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps({k: result[k] for k in ['source_sha256', 'jobs', 'strict_kernel_guards', 'owned_honesty_findings', 'preexisting_findings_preserved']}))
