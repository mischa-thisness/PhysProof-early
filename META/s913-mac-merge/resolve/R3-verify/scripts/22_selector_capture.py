#!/usr/bin/env python3
"""Does the selector-form correction 07 (session 917, target observed, type note) capture a LATER,
genuine event of the still-open session 917?  Scratch only: one synthetic event file is written into the
scratch tree's JOURNAL/events/917/ (never emitted, never in a checkout)."""
import importlib.util, json, subprocess, sys
from pathlib import Path
V=Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify')
spec=importlib.util.spec_from_file_location('h',V/'scripts/11_validate.py'); h=importlib.util.module_from_spec(spec); spec.loader.exec_module(h)
log=[]
recs=h.R3/'records'
default=sorted(recs.glob('0*.input.json')); byid=sorted((recs/'alt-event-by-id').glob('*.json'))
hb=h.WT/'META/s913-mac-merge/resolve/R1/heartbeats.merged.md'
tree,_,_=h.run('H-selector+byid-then-real-event',default+byid,hb,log)
ev={'type':'note','target':'observed','message':'SYNTHETIC stand-in for a genuine later observation of session 917',
    'timestamp':'2026-10-06T15:00:00+00:00','event_id':'00000000-0000-4000-8000-000000000917','session_id':'917',
    'agent':'claude-fable','attribution':'explicit'}
d=tree/'JOURNAL/events/917'; d.mkdir(parents=True); (d/(ev['event_id']+'.json')).write_text(json.dumps(ev,indent=2)+'\n')
r,rep=h.build(tree,'H.after-real-event')
log.append('after one genuine-looking 917 note/observed event is archived: '+r.stdout.strip())
for f in rep['followups']:
    if f['id'].startswith('test-event'):
        log.append(f"  {f['id']}: match_status={f['match_status']} matched_event_ids={f['matched_event_ids']}")
log.append('warnings: '+json.dumps(rep['warnings']))
(h.OUT/'selector-capture.log').write_text('\n'.join(log[-12:])+'\n'); print('\n'.join(log[-12:]))
