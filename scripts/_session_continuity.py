"""Immutable authored research records. No network, inferred verdicts, or history rewrites."""
from __future__ import annotations

from collections import defaultdict
from datetime import datetime, timezone
import fcntl
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tempfile
from urllib.parse import urlsplit
import uuid

SAFE_ID=re.compile(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$')
KINDS={'session','investigation','followup','decision'}
AFFIRMATIVE={'answered','resolved','verified'}
PUBLIC_ROOTS={'JOURNAL','META','docs','PhysProof','Papers','dashboard','scripts','tests','data'}
PUBLIC_DOT_FILES={'.roads.json','.proof-kind-summary.json','.axiom-closure-census.json','.progress-observatory.json'}
MAX_RECORD_BYTES=128*1024


def utc_now():
    return datetime.now(timezone.utc).isoformat().replace('+00:00','Z')


def identifier(value, field='id'):
    if not isinstance(value,str) or not SAFE_ID.fullmatch(value):
        raise ValueError(field+' must be a safe ASCII identifier')
    return value


def text(value, field, limit=20000):
    if not isinstance(value,str) or not value.strip() or len(value)>limit or any(ord(c)<32 and c not in '\n\t\r' for c in value):
        raise ValueError(field+' must be nonempty bounded text')


def utc_timestamp(value):
    if not isinstance(value,str):raise ValueError('recorded_at must be a UTC ISO timestamp')
    try:dt=datetime.fromisoformat(value.replace('Z','+00:00'))
    except ValueError:raise ValueError('recorded_at must be a UTC ISO timestamp') from None
    if dt.tzinfo is None or dt.utcoffset().total_seconds()!=0:
        raise ValueError('recorded_at must explicitly use UTC')


def safe_path(value):
    if not isinstance(value,str) or not value or len(value)>512 or '\\' in value or '%' in value or any(ord(c)<32 for c in value):
        raise ValueError('unsafe evidence path')
    p=PurePosixPath(value)
    if p.is_absolute() or '..' in p.parts or value!=str(p) or not p.parts:
        raise ValueError('evidence paths must be normalized project-relative paths')
    if any(x.startswith('.') for x in p.parts) and value not in PUBLIC_DOT_FILES:
        raise ValueError('private or hidden evidence paths are not publishable')
    if p.parts[0] not in PUBLIC_ROOTS and value not in PUBLIC_DOT_FILES and not (len(p.parts)==1 and p.suffix in ('.md','.lean')):
        raise ValueError('evidence path is outside public project sources')
    return p


def safe_url(value):
    if not isinstance(value,str) or len(value)>2048 or any(c.isspace() or ord(c)<32 for c in value) or '\\' in value:
        raise ValueError('unsafe evidence URL')
    u=urlsplit(value)
    if u.scheme not in ('https','http') or not u.hostname or u.username or u.password:
        raise ValueError('evidence URL must be HTTP(S), without credentials')


def evidence_errors(root, evidence):
    if not isinstance(evidence,list) or len(evidence)>100:
        raise ValueError('evidence must be a bounded array')
    missing=[]
    for e in evidence:
        if not isinstance(e,dict) or set(e)-{'label','path','url'} or ('path' in e)==('url' in e):
            raise ValueError('each evidence item needs a label and exactly one path or URL')
        text(e.get('label'),'evidence label',300)
        if 'url' in e:safe_url(e['url']);continue
        path=safe_path(e['path']);p=root
        for part in path.parts:
            p=p/part
            if p.is_symlink():raise ValueError('evidence paths may not traverse symlinks')
        if not p.is_file():missing.append(e['path'])
    return missing


def validate_record(root, record, require_evidence=True):
    if not isinstance(record,dict) or type(record.get('schema_version')) is not int or record['schema_version']!=1:
        raise ValueError('unsupported record schema_version')
    if len(json.dumps(record).encode())>MAX_RECORD_BYTES:raise ValueError('record exceeds size limit')
    common={'schema_version','id','kind','recorded_at','author','session_id','investigation_id','evidence'}
    allowed={
        'session':{'title','outcome','changes','uncertainty','next_decision','investigation_ids'},
        'investigation':{'title','question','session_ids','targets','status'},
        'followup':{'subject','status','summary'},
        'decision':{'decision_id','text','status','falsifier'},
    }
    kind=record.get('kind')
    if not isinstance(kind,str) or kind not in KINDS or set(record)-(common|allowed[kind]):raise ValueError('unknown record kind or fields')
    identifier(record.get('id'));identifier(record.get('session_id'),'session_id')
    utc_timestamp(record.get('recorded_at'));text(record.get('author'),'author',128)
    if 'investigation_id' in record:identifier(record['investigation_id'],'investigation_id')
    missing=evidence_errors(root,record.get('evidence'))
    if require_evidence and missing:raise ValueError('missing local evidence: '+', '.join(missing))
    if kind=='session':
        for field in ('title','outcome','uncertainty','next_decision'):text(record.get(field),field)
        if not isinstance(record.get('changes'),list) or len(record['changes'])>100:raise ValueError('changes must be an array')
        for value in record['changes']:text(value,'change')
        if not isinstance(record.get('investigation_ids',[]),list):raise ValueError('investigation_ids must be an array')
        for value in record.get('investigation_ids',[]):identifier(value,'investigation_ids')
    elif kind=='investigation':
        identifier(record.get('investigation_id'),'investigation_id')
        for field in ('title','question'):text(record.get(field),field)
        for field in ('session_ids','targets'):
            if not isinstance(record.get(field),list) or len(record[field])>500:raise ValueError(field+' must be a bounded array')
        for value in record['session_ids']:identifier(value,'session_ids')
        for value in record['targets']:text(value,'target',300)
        if record.get('status') not in {'open','answered','resolved','revised','paused'}:raise ValueError('invalid investigation status')
    elif kind=='decision':
        identifier(record.get('decision_id'),'decision_id');text(record.get('text'),'text')
        if record.get('status') not in {'open','answered','resolved','revised'}:raise ValueError('invalid decision status')
        if 'falsifier' in record:text(record['falsifier'],'falsifier')
    else:
        text(record.get('summary'),'summary')
        if record.get('status') not in {'open','answered','resolved','revised','verified'}:raise ValueError('invalid followup status')
        subject=record.get('subject')
        if not isinstance(subject,dict) or subject.get('kind') not in {'event','heartbeat','decision','investigation'} or set(subject)-{'kind','id','session_id','target','type'}:
            raise ValueError('invalid followup subject')
        if 'id' in subject:
            identifier(subject['id'],'subject id')
            if set(subject)-{'kind','id'}:raise ValueError('subject identity must use an ID or an exact event selector, not both')
        elif subject['kind']=='event':
            identifier(subject.get('session_id'),'subject session_id');text(subject.get('target'),'subject target',300)
            if 'type' in subject:text(subject['type'],'subject type',80)
        else:raise ValueError('non-event subjects require an ID')
        if record['status'] in AFFIRMATIVE and not record['evidence']:
            raise ValueError('affirmative followups require evidence')
    return missing


def safe_directory(root, parts):
    p=root
    for part in parts:
        p=p/part
        if p.is_symlink():raise ValueError('record directories may not traverse symlinks')
        p.mkdir(exist_ok=True)
        if not p.is_dir():raise ValueError('record parent is not a directory')
    return p


def atomic_create(directory, name, record):
    """Link a completely fsynced file into place; link fails if the ID exists."""
    final=directory/(identifier(name)+'.json')
    data=(json.dumps(record,ensure_ascii=False,indent=2)+'\n').encode()
    fd,tmp=tempfile.mkstemp(prefix='.pending-',suffix='.tmp',dir=directory)
    try:
        with os.fdopen(fd,'wb') as out:
            out.write(data);out.flush();os.fsync(out.fileno())
        os.chmod(tmp,0o644)
        os.link(tmp,final)
        try:
            dfd=os.open(directory,os.O_RDONLY);os.fsync(dfd);os.close(dfd)
        except OSError:pass
    finally:
        try:os.unlink(tmp)
        except FileNotFoundError:pass
    return final


def add_record(root, record):
    root=Path(root).resolve();r=dict(record)
    r.setdefault('schema_version',1);r.setdefault('id',str(uuid.uuid4()));r.setdefault('recorded_at',utc_now())
    validate_record(root,r)
    return atomic_create(safe_directory(root,('JOURNAL','continuity')),r['id'],r)


def prepare_event(root, payload, environ=None):
    env=os.environ if environ is None else environ
    event=dict(payload)
    if event.get('event_id'):
        identifier(event['event_id'],'event_id')
        return event  # A persisted payload retains its original identity and attribution.
    event['event_id']=str(uuid.uuid4());event.setdefault('timestamp',utc_now())
    sid=env.get('PHYSPROOF_SESSION_ID')
    if not sid:
        try:sid=(Path(root)/'.session-number').read_text().strip()
        except OSError:sid=None
    if sid:event['session_id']=identifier(sid,'session_id')
    inv=env.get('PHYSPROOF_INVESTIGATION_ID')
    if inv:event['investigation_id']=identifier(inv,'investigation_id')
    agent=env.get('PHYSPROOF_AGENT')
    if agent:text(agent,'agent',128);event['agent']=agent
    event['attribution']='explicit' if sid else 'unassigned'
    return event


def validate_event(event):
    if not isinstance(event,dict):raise ValueError('event must be an object')
    identifier(event.get('event_id'),'event_id')
    for key in ('session_id','investigation_id'):
        if key in event:identifier(event[key],key)
    for key in ('type','message','timestamp'):text(event.get(key),key,100000)
    utc_timestamp(event['timestamp'])
    if 'agent' in event:text(event['agent'],'agent',128)
    if 'target' in event and not isinstance(event['target'],str):raise ValueError('event target must be text')
    if len(json.dumps(event).encode())>256*1024:raise ValueError('event exceeds archive size limit')


def archive_event(root, event):
    validate_event(event)
    root=Path(root).resolve();event_root=safe_directory(root,('JOURNAL','events'))
    # Lock the directory inode, not an extra tracked lock file. Identity is
    # global even if a caller changes the session folder on a retry.
    fd=os.open(event_root,os.O_RDONLY)
    try:
        fcntl.flock(fd,fcntl.LOCK_EX)
        existing=list(event_root.glob('*/'+event['event_id']+'.json'))
        if existing:
            path=existing[0]
            if len(existing)!=1 or path.is_symlink() or path.parent.is_symlink() or json.loads(path.read_text())!=event:
                raise ValueError('event_id already exists with different content')
            return path
        directory=safe_directory(root,('JOURNAL','events',event.get('session_id','_unassigned')))
        return atomic_create(directory,event['event_id'],event)
    finally:
        fcntl.flock(fd,fcntl.LOCK_UN);os.close(fd)


def subject_key(subject):
    if isinstance(subject,dict) and subject.get('kind')=='heartbeat' and isinstance(subject.get('id'),str):
        subject=dict(subject,id=re.sub(r'^heartbeat-','',subject['id']))
    return json.dumps(subject,sort_keys=True,separators=(',',':'))


def capsule_scopes(record):
    """Explicit investigations are subjects, not authors or timestamps.

    Unscoped legacy capsules share one conservative session-wide bucket.
    A plural capsule participates in every named investigation, so adding an
    extra ID cannot hide disagreement on a shared subject.
    """
    scopes=set(record.get('investigation_ids',[]))
    if record.get('investigation_id'):scopes.add(record['investigation_id'])
    return sorted(scopes) or [None]


def build_report(root):
    root=Path(root).resolve();warnings=[];records=[];events=[]
    def warn(code,message,ids=None,sid=None):
        w=dict(code=code,message=message,record_ids=ids or [])
        if sid:w['session_id']=sid
        warnings.append(w)
    directory=root/'JOURNAL/continuity'
    if directory.is_symlink() or (root/'JOURNAL').is_symlink():warn('unsafe_directory','Continuity directory has a symlink and was not read.')
    else:
        for p in sorted(directory.glob('*.json')):
            try:
                if p.is_symlink() or p.stat().st_size>MAX_RECORD_BYTES:raise ValueError('unsafe or oversized record')
                r=json.loads(p.read_text());missing=validate_record(root,r,require_evidence=False)
                if p.stem!=r['id']:raise ValueError('filename does not match immutable record id')
                row=dict(r,evidence_valid=not missing,record_path=str(p.relative_to(root)))
                if missing:warn('missing_evidence','Recorded local evidence is now missing: '+', '.join(missing),[r['id']],r['session_id'])
                records.append(row)
            except (OSError,ValueError,TypeError) as exc:
                warn('invalid_record',p.name+': '+str(exc))
    event_dir=root/'JOURNAL/events'
    event_sizes={}
    if not event_dir.is_symlink() and not (root/'JOURNAL').is_symlink():
        paths=sorted(event_dir.glob('*/*.json'))
        for p in paths:
            try:
                st_size=p.stat().st_size
                if p.is_symlink() or p.parent.is_symlink() or st_size>256*1024:raise ValueError('unsafe or oversized event')
                e=json.loads(p.read_text());validate_event(e)
                if e['event_id']!=p.stem or e.get('session_id','_unassigned')!=p.parent.name:raise ValueError('event archive identity does not match its path')
                # Preserve the original identity payload; attribution display
                # belongs to consumers and must not invalidate its fingerprint.
                event_sizes[id(e)]=st_size
                events.append(e)
            except (OSError,ValueError,TypeError) as exc:warn('invalid_event',p.name+': '+str(exc))
    # Cap the published archive, never delete source files or silently drop coverage.
    events.sort(key=lambda e:(e.get('timestamp',''),e['event_id']))
    selected=[];event_bytes=0
    for event in reversed(events):
        size=event_sizes.get(id(event)) or len(json.dumps(event,ensure_ascii=False).encode())
        if len(selected)<4000 and event_bytes+size<=2*1024*1024:
            selected.append(event);event_bytes+=size
    omitted=len(events)-len(selected)
    if omitted:warn('events_omitted',str(omitted)+' older archived events are outside this published window.')
    events=list(reversed(selected))
    records.sort(key=lambda r:(r['recorded_at'],r['id']))
    sessions={};investigations=[];followups=[];decisions=[]
    groups=defaultdict(list)
    for r in records:
        if r['kind']=='session':groups[r['session_id']].append(r)
        elif r['kind']=='investigation':investigations.append(r)
        elif r['kind']=='followup':followups.append(r)
        elif r['kind']=='decision':decisions.append(r)
    for sid,rows in groups.items():
        semantic=lambda r:json.dumps({k:r.get(k) for k in ('title','outcome','changes','uncertainty','next_decision','evidence')},sort_keys=True)
        subjects=defaultdict(list)
        for r in rows:
            for scope in capsule_scopes(r):subjects[scope].append(r)
        conflicts=set()
        for scope,accounts in subjects.items():
            if len({semantic(r) for r in accounts})>1:
                ids=[r['id'] for r in accounts];conflicts.update(ids)
                subject='investigation '+scope if scope is not None else 'unscoped session account'
                warn('session_conflict','Capsules disagree on '+subject+'; all versions remain visible.',ids,sid)
        # Keep the v1 envelope for existing consumers, but no last writer can
        # hide an earlier conflict or missing evidence. Readers show all rows.
        for r in rows:r['conflict']=r['id'] in conflicts
        sessions[sid]=dict(rows[-1],records=rows,conflict=bool(conflicts),
                           evidence_valid=all(r['evidence_valid'] for r in rows))
    heartbeat_ids=[]
    hb_path=root/'heartbeats.md'
    if hb_path.is_file() and not hb_path.is_symlink():
        try:heartbeat_ids=re.findall(r'^###\s+Heartbeat\s+#?([A-Za-z0-9._-]+)\b',hb_path.read_text(errors='replace'),re.M)
        except OSError:heartbeat_ids=[]
    event_followups=defaultdict(list)
    events_by_id={e['event_id']:e for e in events}
    events_by_st=defaultdict(list)
    for e in events:
        events_by_st[(e.get('session_id'),e.get('target'))].append(e)
    for f in followups:
        subject=f['subject'];kind=subject['kind'];matches=[]
        if kind=='event':
            if 'id' in subject:
                cand=events_by_id.get(subject['id'])
                if cand is not None:
                    matches.append(cand['event_id'])
                    event_followups[cand['event_id']].append(f)
            else:
                for e in events_by_st.get((subject['session_id'],subject['target']),()):
                    if 'type' not in subject or e.get('type')==subject['type']:
                        matches.append(e['event_id'])
                        event_followups[e['event_id']].append(f)
        elif kind in ('decision','investigation'):
            identity=kind+'_id';items=decisions if kind=='decision' else investigations
            matches=[r['id'] for r in items if subject['id'] in (r['id'],r.get(identity))]
        elif kind=='heartbeat':
            hb_id=re.sub(r'^heartbeat-','',subject['id'])
            matches=['heartbeat-'+h for h in heartbeat_ids if h==hb_id]
        f.update(subject_key=subject_key(subject),match_status='identified' if len(matches)==1 else 'ambiguous' if len(matches)>1 else 'unresolved',
                 matched_event_ids=matches if kind=='event' else [],matched_record_ids=matches if kind!='event' else [])
        if len(matches)>1:warn('ambiguous_subject','Follow-up subject matches multiple records; no resolution is inferred.',[f['id']],f['session_id'])
    for e in events:
        efs=event_followups.get(e['event_id'])
        if efs:
            e['followup_ids']=[f['id'] for f in efs]
            if any(f.get('evidence_valid') and f.get('status')=='revised' for f in efs):
                e['effective_status']='revised'
    for kind,items in (('decision',decisions),('investigation',investigations)):
        identity=kind+'_id';same=defaultdict(list)
        for r in items:same[r[identity]].append(r)
        for key,rows in same.items():
            fs=[f for f in followups if f['subject']['kind']==kind and f['subject'].get('id') in ({key}|{r['id'] for r in rows})]
            valid=[f for f in fs if f['evidence_valid']]
            fingerprints={'affirmative' if f['status'] in AFFIRMATIVE else f['status'] for f in valid}
            base_signatures={json.dumps({k:v for k,v in r.items() if k not in ('id','recorded_at','author','session_id','evidence_valid','record_path')},sort_keys=True) for r in rows}
            conflict=len(base_signatures)>1 or len(fingerprints)>1 or any(f['match_status']=='ambiguous' for f in valid)
            for r in rows:
                # Compatible positive observations do not contradict solely
                # because they use different prose or resolution vocabulary.
                positive_status='resolved' if any(f['status']=='resolved' for f in valid) else valid[-1]['status'] if valid else r['status']
                status='conflict' if conflict else positive_status
                if not r['evidence_valid'] or (status in AFFIRMATIVE and not r['evidence'] and not valid):status='unverified'
                r.update(effective_status=status,conflict=conflict,followup_ids=[f['id'] for f in fs])
            if conflict:warn(kind+'_conflict','Contradictory or ambiguous authored dispositions remain unresolved.',[r['id'] for r in rows]+[f['id'] for f in fs])
    # Multiple event/heartbeat follow-ups are not silently ordered into a winner.
    grouped_followups=defaultdict(list)
    for f in followups:grouped_followups[f['subject_key']].append(f)
    for fs in grouped_followups.values():
        conflict=len({'affirmative' if f['status'] in AFFIRMATIVE else f['status'] for f in fs if f['evidence_valid']})>1
        for f in fs:f['conflict']=conflict
        if conflict:warn('followup_conflict','Multiple follow-ups disagree; read each dated account.',[f['id'] for f in fs])
    if not records:warn('missing_records','No authored continuity records are available; historical journals remain the source.')
    try:revision=subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],stderr=subprocess.DEVNULL,timeout=5).decode().strip()
    except (OSError,subprocess.SubprocessError):revision='unknown'
    return dict(schema_version=1,generated_at=utc_now(),source_revision=revision,sessions=sessions,
                investigations=investigations,followups=followups,decisions=decisions,events=events,
                events_omitted=omitted,event_window_limit=dict(records=4000,bytes=2*1024*1024),warnings=warnings)


def check_session(root, session_id):
    identifier(session_id,'session_id');report=build_report(root);capsule=report['sessions'].get(session_id)
    legacy=session_id.isdigit() and int(session_id)<916
    errors=[]
    if not capsule and not legacy:errors.append('Missing authored session capsule for '+session_id)
    if capsule and (capsule['conflict'] or not capsule['evidence_valid']):errors.append('Session capsule has conflicting claims or missing evidence')
    for w in report['warnings']:
        if w['code'] in ('invalid_record','unsafe_directory') or (w.get('session_id')==session_id and w['code']=='missing_evidence'):errors.append(w['message'])
    return dict(ok=not errors,legacy=legacy and not capsule,session_id=session_id,errors=errors)
