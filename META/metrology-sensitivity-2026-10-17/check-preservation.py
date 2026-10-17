#!/usr/bin/env python3
import hashlib,json,pathlib,subprocess
m=pathlib.Path(__file__).parent
r=json.loads((m/'preservation.json').read_text())
a=subprocess.check_output(['git','show',r['base']+':'+r['path']]);b=pathlib.Path(r['path']).read_bytes()
assert a==b and hashlib.sha256(b).hexdigest()==r['sha256']
v=json.loads((m/'validation.json').read_text())
for p,h in v['source_sha256'].items():assert hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()==h
print('PASS: old validation bytes and final source hashes')
