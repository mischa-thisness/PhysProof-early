#!/usr/bin/env python3
"""Run fixes/pre-submit-check.sh on a scratch tree in the intended pre-submit state (12 Mac records,
R1's merged heartbeats.md, evidence in place) and on the same tree after one add (must then FAIL check 3)."""
import importlib.util, subprocess, sys
from pathlib import Path
V=Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify')
spec=importlib.util.spec_from_file_location('h',V/'scripts/11_validate.py'); h=importlib.util.module_from_spec(spec); spec.loader.exec_module(h)
tree=h.fresh('P-presubmit'); h.place_evidence(tree,h.WT/'META/s913-mac-merge/resolve/R1/heartbeats.merged.md')
stage=h.R3/'dryrun-2026-10-05/META/s913-mac-merge/continuity-inputs'
r=subprocess.run(['bash',str(V/'fixes/pre-submit-check.sh'),str(tree),str(stage)],capture_output=True,text=True,env=h.env(tree))
print('--- intended state: rc',r.returncode); print(r.stdout.replace(str(tree),'<tree>'),r.stderr)
a=subprocess.run([sys.executable,str(tree/'scripts/session-record.py'),'add','--file',str(stage/'01-two-seat-merge-investigation.input.json')],capture_output=True,text=True,env=h.env(tree))
r=subprocess.run(['bash',str(V/'fixes/pre-submit-check.sh'),str(tree),str(stage)],capture_output=True,text=True,env=h.env(tree))
print('--- after a partial submit (one add): rc',r.returncode); print('\n'.join(l for l in r.stdout.splitlines() if l.startswith(('FAIL','PRE'))))
