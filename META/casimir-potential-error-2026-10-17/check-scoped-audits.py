#!/usr/bin/env python3
"""Read-only scoped heuristic audits; print JSON, write no shared reports."""
import importlib.util
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path('scripts').resolve()))
import plg_lib

def load(name):
    spec = importlib.util.spec_from_file_location(name, 'scripts/' + name + '.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

conditional = load('detect-conditional-form')
axiom = load('detect-axiom-discharge')
exfalso = load('detect-exfalso-vacuous')
paths = ['PhysProof/Physics/CondensedMatter/TorsionalPotentialError.lean',
         'PhysProof/Validation/CondensedMatter/CasimirPotentialBridge.lean']
axioms = axiom.collect_axioms(axiom.find_lean_files('PhysProof'))
out = []
for path in paths:
    text = pathlib.Path(path).read_text()
    theorems = conditional.extract_theorems(path)
    findings = []
    for theorem in theorems:
        classification, reason = conditional.classify_theorem(theorem)
        if classification:
            findings.append({'name': theorem['name'], 'classification': classification, 'reason': reason})
    discharges = [{'name': t['name'], 'axiom': found}
                  for t in axiom.extract_theorem_proofs(path)
                  if (found := axiom.classify_discharge(t['proof_text'], axioms))]
    contradictions = [t['name'] for t in exfalso.extract_theorems_with_context(path)
                      if exfalso.is_exfalso_proof(t['proof_clean'])]
    block = re.search(r'/\- PLAIN\n(.*?)\n\-/', text, re.S).group(1)
    out.append({'path': path, 'theorems': len(theorems), 'conditional_form_findings': findings,
                'axiom_discharge_findings': discharges, 'exfalso_findings': contradictions,
                'plg': plg_lib.validate_plg(plg_lib.parse_lean_plg(block)),
                'no_sorry_token': not re.search(r'\bsorry\b', text),
                'guard_count': text.count('assert_pure_kernel ')})
print(json.dumps(out, indent=2))
assert all(not r['conditional_form_findings'] and not r['axiom_discharge_findings']
           and not r['exfalso_findings'] and r['plg'][0] and r['no_sorry_token'] for r in out)
