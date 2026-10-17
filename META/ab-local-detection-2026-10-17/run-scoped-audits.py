"""Read source with repository scanners without writing canonical reports."""
from pathlib import Path
import importlib.util,json,hashlib,re
root=Path.cwd();meta=Path(__file__).resolve().parent

def load(name,file):
 s=importlib.util.spec_from_file_location(name,root/'scripts'/file)
 m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
cf=load('cf','detect-conditional-form.py');ad=load('ad','detect-axiom-discharge.py')
ef=load('ef','detect-exfalso-vacuous.py');plg=load('plg','plg_lib.py')
axioms=ad.collect_axioms(ad.find_lean_files(root/'PhysProof'))
paths=['PhysProof/Physics/Quantum/AharonovBohmLocalMeasurement.lean','PhysProof/Validation/QuantumInfo/AharonovBohmLocalDetectionBridge.lean']
rows=[]
for p in paths:
 text=(root/p).read_text();thms=cf.extract_theorems(root/p)
 row={'path':p,'source_sha256':hashlib.sha256(text.encode()).hexdigest(),'theorems':len(thms),
 'conditional_form_findings':[{'name':t['name'],'finding':cf.classify_theorem(t)} for t in thms if cf.classify_theorem(t)[0]],
 'axiom_discharge_findings':[t['name'] for t in ad.extract_theorem_proofs(root/p) if ad.classify_discharge(t['proof_text'],axioms)],
 'exfalso_findings':[t['name'] for t in ef.extract_theorems_with_context(root/p) if ef.is_exfalso_proof(t['proof_clean'])],
 'plg':plg.validate_plg(plg.parse_lean_plg(text)),'guard_count':text.count('assert_pure_kernel '),'no_sorry_token':not bool(re.search(r'\bsorry\b',text))}
 rows.append(row)
(meta/'scoped-audits.json').write_text(json.dumps(rows,indent=2)+'\n')
for row in rows:print(row)
