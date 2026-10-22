from pathlib import Path
import hashlib,json,subprocess,shutil
m=Path(__file__).resolve().parent;r=m.parent.parent;s=r/'PhysProof/Physics/QFT/FreeField/PoincareFourierAction.lean';scope=m/'scan-scope'; scope.mkdir(exist_ok=True);p=scope/s.name;shutil.copy2(s,p)
results={}
for name in ['detect-conditional-form','detect-axiom-discharge','detect-exfalso-vacuous','detect-unused-hypothesis','detect-degenerate-witness']:
 cmd=['python3','scripts/'+name+'.py','--root',str(scope),'--json']
 z=subprocess.run(cmd,cwd=r,capture_output=True,text=True)
 (m/(name+'.json')).write_text(z.stdout);(m/(name+'.stderr')).write_text(z.stderr)
 try:d=json.loads(z.stdout)
 except ValueError:d={}
 results[name]={'exit_code':z.returncode,'command':cmd,'summary':d.get('stats',d.get('summary',{})),'findings_count':sum(len(d.get(k,[])) for k in ['findings','conditional_form','tautological','mode_a_findings','mode_b_findings','registry_violations'])}
p.rename(scope/(s.name+'.txt'))
report={'source_sha256':hashlib.sha256(s.read_bytes()).hexdigest(),'scope':'Exact owned-source bytes; --root prevents canonical report writes. Scan source preserved as .lean.txt after execution.','results':results}
(m/'scans.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
