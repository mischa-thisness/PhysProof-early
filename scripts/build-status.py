#!/usr/bin/env python3
"""Commit-bound build telemetry. Called under lake-build.sh's project lock."""
import argparse,datetime,hashlib,json,os,pathlib,subprocess,tempfile
try:
    import psutil
except ImportError:  # optional: declared in pyproject.toml; /proc covers Linux without it
    psutil=None
ROOT=pathlib.Path(__file__).resolve().parent.parent
p=argparse.ArgumentParser();p.add_argument('action',choices=['start','finish']);p.add_argument('--pid',type=int);p.add_argument('--log');p.add_argument('--target',default='');p.add_argument('--exit-code',type=int)
a=p.parse_args()
def fingerprint():
    h=hashlib.sha256()
    for path in sorted([*ROOT.glob('PhysProof/**/*.lean'),*ROOT.glob('vendor/**/*.lean'),ROOT/'PhysProof.lean',ROOT/'lean-toolchain',ROOT/'lake-manifest.json',ROOT/'lakefile.lean',ROOT/'lakefile.toml']):
        if path.exists():h.update(str(path.relative_to(ROOT)).encode());h.update(path.read_bytes())
    return h.hexdigest()
def process_started_at(pid):
    """Process creation time in epoch seconds (psutil's definition), or None if unknown."""
    if psutil is not None:
        try:return psutil.Process(pid).create_time()
        except psutil.Error:return None
    try:
        stat=pathlib.Path(f'/proc/{pid}/stat').read_text()
        ticks=int(stat[stat.rindex(')')+2:].split()[19])
        btime=next(int(line.split()[1]) for line in pathlib.Path('/proc/stat').read_text().splitlines() if line.startswith('btime '))
        return btime+ticks/os.sysconf('SC_CLK_TCK')
    except (OSError,ValueError,IndexError,StopIteration,AttributeError):return None
def write(path,data):
    fd,tmp=tempfile.mkstemp(dir=ROOT,prefix='.build-status-')
    with os.fdopen(fd,'w') as stream:json.dump(data,stream)
    os.replace(tmp,path)
path=ROOT/'.build-status.json'
if a.action=='start':
    revision=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    dirty=bool(subprocess.check_output(['git','status','--porcelain','--','PhysProof','vendor','PhysProof.lean','lean-toolchain','lake-manifest.json','lakefile.lean','lakefile.toml'],cwd=ROOT,text=True).strip())
    write(path,{'state':'running','pid':a.pid,'process_started_at':process_started_at(a.pid),'log':a.log,'target':a.target,'started_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'revision':revision,'source_fingerprint':fingerprint(),'sources_clean':not dirty})
else:
    record=json.loads(path.read_text())
    if record['pid']!=a.pid:raise SystemExit('Build status owner mismatch')
    record.update(state='passed' if a.exit_code==0 else 'failed',exit_code=a.exit_code,finished_at=datetime.datetime.now(datetime.timezone.utc).isoformat())
    record['inputs_unchanged']=record['source_fingerprint']==fingerprint()
    write(path,record)
    if a.exit_code==0 and not record['target'] and record['inputs_unchanged'] and record['sources_clean']:
        write(ROOT/'.verified-build-status.json',{k:record[k] for k in ['revision','finished_at','source_fingerprint']})
