#!/usr/bin/env python3
"""Compare the exact original HOM interfaces and evidence against the candidate."""
import hashlib
import importlib.util
import json
import pathlib
import re
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[2]
BASE = 'add8b652ac539b04de6490baabed89bc7f7070ca'
PATH = 'PhysProof/Validation/QuantumInfo/HOMDipTest.lean'
spec = importlib.util.spec_from_file_location('bounds', ROOT / 'scripts/check-bound-widening.py')
bounds = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bounds)
old = subprocess.check_output(['git', 'show', BASE + ':' + PATH], cwd=ROOT, text=True)
new = (ROOT / PATH).read_text()

def signature_map(text):
    text = bounds.blank_lean_comments(text)
    pattern = r'^(?:noncomputable\s+)?(?:theorem|def|inductive)\s+([\w.]+)\b(.*?)(?::=|\bwhere\b|(?=\n\n))'
    return {m.group(1): re.sub(r'\s+', ' ', m.group(0)).strip()
            for m in re.finditer(pattern, text, re.M | re.S)}
old_signatures, new_signatures = signature_map(old), signature_map(new)
assert old_signatures, 'No original signatures found'
for name, signature in old_signatures.items():
    assert new_signatures.get(name) == signature, (name, signature, new_signatures.get(name))

experiment_pattern = r'/\- @experiment\n.*?\n\-/'
old_rows = re.search(experiment_pattern, old, re.S).group(0)
new_rows = re.search(experiment_pattern, new, re.S).group(0)
assert old_rows == new_rows, 'Experiment block changed'

old_clean, new_clean = bounds.blank_lean_comments(old), bounds.blank_lean_comments(new)
measurement_pattern = r'def (\w+) : Measurement where\s+(.*?dimension := [^\n]+)'
measurements = re.findall(measurement_pattern, old_clean, re.S)
for name, body in measurements:
    new_body = re.search(r'def ' + re.escape(name) + r' : Measurement where\s+(.*?dimension := [^\n]+)', new_clean, re.S).group(1)
    assert re.sub(r'\s+', ' ', body) == re.sub(r'\s+', ' ', new_body), name

instance_pattern = r'noncomputable instance : TestablePrediction (\w+) where\s+(.*?measurement := [^\n]+)'
instances = re.findall(instance_pattern, old_clean, re.S)
for name, body in instances:
    new_body = re.search(r'noncomputable instance : TestablePrediction ' + re.escape(name) + r' where\s+(.*?measurement := [^\n]+)', new_clean, re.S).group(1)
    assert re.sub(r'\s+', ' ', body) == re.sub(r'\s+', ' ', new_body), name

result = {
    'status': 'PASS', 'base': BASE, 'path': PATH,
    'original_named_interfaces': sorted(old_signatures),
    'original_named_interface_count': len(old_signatures),
    'measurement_definitions_preserved': [name for name, _ in measurements],
    'prediction_instances_preserved': [name for name, _ in instances],
    'experiment_block_byte_identical': True,
    'experiment_block_sha256': hashlib.sha256(old_rows.encode()).hexdigest(),
    'candidate_sha256': hashlib.sha256(new.encode()).hexdigest()
}
print(json.dumps(result, indent=2))
