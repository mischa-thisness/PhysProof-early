from pathlib import Path
import hashlib,json,subprocess,shutil
root=Path.cwd();m=root/'META/borel-pvm-isometric-compression-2026-10-22'
src=root/'PhysProof/Analysis/SpectralTheory/BorelPVMIsometricCompression.lean'
scratch=m/'scratch/PhysProof/Analysis/SpectralTheory';scratch.mkdir(parents=True,exist_ok=True)
shutil.copy2(src,scratch/src.name)
result={}
for name in ['conditional-form','exfalso-vacuous','axiom-discharge','unused-hypothesis']:
    r=subprocess.run(['python3',str(root/'scripts'/f'detect-{name}.py'),'--root',str(m/'scratch/PhysProof'),'--json'],capture_output=True,text=True)
    (m/f'scan-{name}.json').write_text(r.stdout)
    (m/f'scan-{name}.stderr').write_text(r.stderr)
    result[name]={'exit':r.returncode,'output_sha256':hashlib.sha256(r.stdout.encode()).hexdigest()}
result['source_sha256']=hashlib.sha256(src.read_bytes()).hexdigest()
(m/'scan-results.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
