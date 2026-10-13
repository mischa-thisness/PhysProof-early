#!/usr/bin/env python3
import datetime, hashlib, json, subprocess, time
from pathlib import Path
from urllib.request import Request, urlopen
root=Path('/home/mischa/projects/PhysProof')
record_path='JOURNAL/continuity/s954-codex-combined-publication.json'
head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
record=json.loads((root/record_path).read_text())
expected=json.loads((root/'.session-continuity.json').read_text())
request=Request('https://physproof.thisness.us/api/session-continuity?_readback='+str(time.time_ns()),headers={'User-Agent':'PhysProof-session-readback/1.0','Cache-Control':'no-cache'})
with urlopen(request,timeout=45) as response:
 assert response.status==200
 raw=response.read(); live=json.loads(raw)
assert live==expected, 'Live continuity differs from exact canonical published continuity'
found=[r for r in live['followups'] if r['id']==record['id']]
assert len(found)==1
for k,v in record.items(): assert found[0][k]==v, k
assert found[0]['evidence_valid'] is True
assert found[0].get('conflict',False) is False
assert subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()==head
receipt={'status':'PASS','checked_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'data_commit':head,'record_id':record['id'],'record_path':record_path,'record_sha256':hashlib.sha256((root/record_path).read_bytes()).hexdigest(),'public_response_sha256':hashlib.sha256(raw).hexdigest(),'exact_report_equality':True,'exact_authored_fields_equality':True,'scope':'Post-commit public continuity readback; receipt deliberately remains external to the commit it verifies.'}
Path(__file__).with_suffix('.json').write_text(json.dumps(receipt,indent=2)+'\n')
print('PASS: final authored publication followup and complete continuity report match the public response')
