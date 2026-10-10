#!/usr/bin/env python3
"""Read-only preservation guard. No local writes, publication, or credentials."""
import sys
sys.dont_write_bytecode = True
import argparse, collections, concurrent.futures, datetime, hashlib, importlib.util, json, re, subprocess
from pathlib import Path
DEFAULT_ROOT = Path('/home/mischa/.codex/worktrees/life-computation-intake/PhysProof')
DEFAULT_SOURCE = Path('/home/mischa/projects/PhysProof')
HB_FIELDS = ('n','label','subagent','date','time','session','title','authorship','body_md','svg','haiku')
PATTERNS = ['.session-number','heartbeats.md','JOURNAL/session-935.md','JOURNAL/session-936.md','JOURNAL/session-936.svg','JOURNAL/session-936.mobile.svg','JOURNAL/continuity/*.json','JOURNAL/events/935/*.json','JOURNAL/events/936/*.json','META/s936-grid-integration/**/*','META/s936-grid-heartbeat-readback.json','META/s935-coulomb-integration/publication-failures/**/*','META/s936-startup/**/*']
PATTERNS += ['META/graph-decoration-removal-2026-10-09/**/*', 'META/header-refinement-2026-10-09/**/*', 'META/compact-header-stats-2026-10-09/**/*', 'dashboard/src/html/client-app.js', 'dashboard/src/styles/base.js', 'dashboard/src/styles/design-system.js', 'dashboard/src/styles/responsive.js']
# Include the complete published Honest Ledger source/document scope, not only header files.
PATTERNS += ['META/honest-ledger-review-2026-10-09/**/*',
    'dashboard/src/html/honest-ledger.js', 'dashboard/src/styles/honest-ledger.js',
    'dashboard/src/html/unified-validation.html', 'dashboard/src/html/openai-math.html',
    'dashboard/src/validation/main.js', 'dashboard/src/index.js', 'dashboard/src/lib/site-registry.js',
    'dashboard/esbuild.config.mjs', 'dashboard/src/html/astra-nature-text.js',
    'scripts/build-astra-nature.mjs', 'GPT-6-Astra.Nature.md', 'README.md', 'CLAUDE.md',
    'Claude.Nature.md', 'scripts/update-claude-context.sh', 'tests/honest-ledger-browser.cjs',
    'docs/DASHBOARD-GUIDE.md']
PATTERNS += ['JOURNAL/activity.log', 'JOURNAL/activity-archive/**/*']
def sha(b): return hashlib.sha256(b).hexdigest()
def packed(x): return json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(',',':')).encode()
def head(root): return subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],text=True).strip()
def source_paths(root):
    paths = sorted({p for pattern in PATTERNS for p in root.glob(pattern) if p.is_file()})
    for p in paths:
        if p.is_symlink() or not p.resolve().is_relative_to(root.resolve()): raise RuntimeError('Unsafe source path: '+str(p))
    return {str(p.relative_to(root)):p for p in paths}
def inventory(root): return {rel:{'sha256':sha(p.read_bytes()),'bytes':p.stat().st_size} for rel,p in source_paths(root).items()}
def heartbeat_rows(root):
    spec=importlib.util.spec_from_file_location('preservation_hb',root/'scripts/extract-heartbeats.py')
    mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
    return mod.parse((root/'heartbeats.md').read_text())
def heartbeat_identities(rows):
    counter=collections.Counter(sha(packed({k:r.get(k) for k in HB_FIELDS})) for r in rows)
    identity={sha(packed({k:r.get(k) for k in HB_FIELDS})): {k:r.get(k) for k in ('label','session','subagent','date','time','title')} for r in rows}
    return [{'sha256':h,'count':n,'identity':identity[h]} for h,n in sorted(counter.items())]
def hb_counter(rows): return collections.Counter({r['sha256']:r['count'] for r in rows})
def event_rows(root): return [json.loads(p.read_text()) for p in (root/'JOURNAL/events').glob('*/*.json')]
def event_identities(rows): return {r['event_id']:sha(packed(r)) for r in rows}
def record_rows(root): return {r['id']:r for p in (root/'JOURNAL/continuity').glob('*.json') for r in [json.loads(p.read_text())]}
def live_records(report):
    rows=[r for s in report['sessions'].values() for r in s.get('records',[s])]
    for key in ('investigations','followups','decisions'): rows+=report[key]
    return {r['id']:r for r in rows}
def fetch_live():
    stamp=datetime.datetime.now(datetime.timezone.utc).isoformat(); suffix=str(datetime.datetime.now().timestamp())
    def fetch(endpoint):
        data=subprocess.check_output(['curl','-fsS','--connect-timeout','10','--max-time','30','-H','Cache-Control: no-cache','https://physproof.thisness.us/api/'+endpoint+'?preservation_check='+suffix])
        return endpoint,{'raw_sha256':sha(data),'bytes':len(data),'payload':json.loads(data)}
    with concurrent.futures.ThreadPoolExecutor(max_workers=5) as executor: values=dict(executor.map(fetch,['heartbeats','session-continuity','progress','history','roadmap']))
    return stamp,values

def check(root,source,manifest,phase):
    errors=[]
    before=inventory(source)
    if head(source)!=manifest['canonical_head_after']:errors.append('Canonical HEAD moved after snapshot')
    if before!=manifest['source_inventory_after']:errors.append('Canonical source inventory changed after snapshot; refresh the scoped snapshot')
    local_hb=heartbeat_identities(heartbeat_rows(root)); local_events=event_identities(event_rows(root)); local_records=record_rows(root)
    if hb_counter(manifest['canonical_heartbeat_identities'])-hb_counter(local_hb):errors.append('Borrowed heartbeat content is missing or changed locally')
    for item in manifest['copied_files']:
        p=root/item['path']
        if not p.is_file():errors.append('Copied file missing: '+item['path']);continue
        b=p.read_bytes()
        if item['path']=='heartbeats.md':continue
        if item['path']=='.session-number':
            if int(b.strip())<int(manifest['canonical_session']):errors.append('Session high-water mark regressed')
        elif re.fullmatch(r'JOURNAL/session-\d+\.md',item['path']):
            if sha(b[:item['bytes']])!=item['destination_after_sha256']:errors.append('Historical journal changed non-additively: '+item['path'])
        elif sha(b)!=item['destination_after_sha256']:errors.append('Copied immutable bytes changed: '+item['path'])
    stamp,live=fetch_live(); live_hb=heartbeat_identities(live['heartbeats']['payload']['entries']);live_events=event_identities(live['session-continuity']['payload']['events']);lr=live_records(live['session-continuity']['payload'])
    if hb_counter(live_hb)-hb_counter(local_hb):errors.append('Live heartbeat content is missing or changed in the proposed local source')
    for eid,h in live_events.items():
        if local_events.get(eid)!=h:errors.append('Live event missing or changed locally: '+eid)
    for rid,r in lr.items():
        original=local_records.get(rid)
        if not original or any(r.get(k)!=v for k,v in original.items()):errors.append('Live record missing or changed locally: '+rid)
    if phase=='post':
        if hb_counter(manifest['canonical_heartbeat_identities'])-hb_counter(live_hb):errors.append('Preserved heartbeat not present in live collection')
        for eid,h in manifest['canonical_event_identities'].items():
            if live_events.get(eid)!=h:errors.append('Preserved event missing or changed live: '+eid)
        for rid in manifest['copied_record_ids']:
            original=local_records.get(rid);r=lr.get(rid)
            if not original or not r or any(r.get(k)!=v for k,v in original.items()):errors.append('Preserved authored record missing or changed live: '+rid)
    if inventory(source)!=before:errors.append('Canonical source moved during this check')
    result={'checked_at':stamp,'phase':phase,'status':'FAIL' if errors else 'PASS','errors':errors,'live_heartbeats':sum(hb_counter(live_hb).values()),'live_events':len(live_events),'local_heartbeats':sum(hb_counter(local_hb).values()),'local_events':len(local_events),'live_history_latest':live['history']['payload'][-1],'live_response_sha256':{k:v['raw_sha256'] for k,v in live.items()},'limits':'Read-only inclusion and source stability check; not a publication lock, proof verification or global freshness receipt.'}
    print(json.dumps(result,indent=2));return 1 if errors else 0

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--root',type=Path,default=DEFAULT_ROOT);p.add_argument('--source',type=Path,default=DEFAULT_SOURCE);p.add_argument('--manifest',type=Path);p.add_argument('--phase',choices=['pre','post'],default='pre');a=p.parse_args()
    return check(a.root,a.source,json.loads((a.manifest or a.root/'META/life-computation-2026-10-09/publication-preservation-activity.json').read_text()),a.phase)
if __name__=='__main__':raise SystemExit(main())
