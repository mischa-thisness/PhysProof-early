#!/usr/bin/env python3
import pathlib,json,hashlib,subprocess
m=pathlib.Path(__file__).parent
p=json.loads((m/'preservation.json').read_text());v=json.loads((m/'validation.json').read_text())
for f,h in p['sha256'].items():
 old=subprocess.check_output(['git','show',p['base']+':'+f]);new=pathlib.Path(f).read_bytes()
 assert old==new and hashlib.sha256(new).hexdigest()==h,f
for f,h in v['source_sha256'].items():assert hashlib.sha256(pathlib.Path(f).read_bytes()).hexdigest()==h,f
r=json.loads((m/'full-build-receipt.json').read_text());assert r['source_frozen'] and r['source_sha256']==v['source_sha256']
print('PASS: preserved old sources/root/pins and final frozen source hashes')
