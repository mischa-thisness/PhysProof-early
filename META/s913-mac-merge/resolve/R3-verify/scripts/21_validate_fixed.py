#!/usr/bin/env python3
"""Validate the FIXED inputs (fixes/records) with the Mac validator in scratch; check the patch applies."""
import importlib.util, json, shutil, subprocess, sys
from pathlib import Path
V=Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify')
spec=importlib.util.spec_from_file_location('h',V/'scripts/11_validate.py'); h=importlib.util.module_from_spec(spec); spec.loader.exec_module(h)
log=[]
# 1. the patch applies to a scratch copy of R3/gen_records.py and reproduces fixes/gen_records.fixed.py
pt=h.SCR/'patchtest'; shutil.rmtree(pt,ignore_errors=True); pt.mkdir(parents=True)
shutil.copy2(h.R3/'gen_records.py',pt/'gen_records.py')
r=subprocess.run(['patch','-p1','-i',str(V/'fixes/gen_records.patch')],cwd=pt,capture_output=True,text=True)
log.append(f'patch rc={r.returncode} {r.stdout.strip()} {r.stderr.strip()}')
log.append(f'patched == fixed: {(pt/"gen_records.py").read_bytes()==(V/"fixes/gen_records.fixed.py").read_bytes()}')
g=subprocess.run([sys.executable,'gen_records.py'],cwd=pt,capture_output=True,text=True)
same=all((pt/'records'/p.relative_to(V/'fixes/records')).read_bytes()==p.read_bytes() for p in (V/'fixes/records').rglob('*.json'))
log.append(f'regenerated in scratch rc={g.returncode}; identical to fixes/records: {same}')
# 2. validator
recs=V/'fixes/records'
default=sorted(recs.glob('0*.input.json')); byid=sorted((recs/'alt-event-by-id').glob('*.json'))
opt=sorted((recs/'optional').glob('*.json')); prop=sorted((recs/'proposed').glob('*.json'))
hb=h.WT/'META/s913-mac-merge/resolve/R1/heartbeats.merged.md'
orig_place=h.place_evidence
def place(tree,hbsrc):
    orig_place(tree,hbsrc)
    d=tree/'scripts/start-session.sh'; shutil.copy2(h.WT/'scripts/start-session.sh',d)
h.place_evidence=place
h.run('FIX-byid+08',default[:4]+byid+prop,hb,log)
h.run('FIX-selector+o1+08',default+opt+prop,hb,log)
# 3. the decision shows up as pending in the Mac line's carry-forward filter (re-implemented: status not affirmative)
rep=json.loads((h.SCR/'FIX-byid+08.after.session-continuity.json').read_text())
log.append('pending decisions after: '+json.dumps([(d['decision_id'],d.get('effective_status',d['status'])) for d in rep['decisions'] if d.get('conflict') or d.get('effective_status',d.get('status')) not in ('answered','resolved','verified')]))
(h.OUT/'validate-fixed.log').write_text('\n'.join(log)+'\n'); print('\n'.join(log))
