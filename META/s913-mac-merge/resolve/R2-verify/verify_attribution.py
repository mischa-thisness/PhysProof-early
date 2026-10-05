#!/usr/bin/env python3
"""R2-verify: what the session-identity readers see in the MERGED activity.log.
Own implementation of scripts/activity_log.py iter_events semantics (read at the merge worktree):
event line regex, multi-line join, session_start sets id from target then message via
session[_\\s]+(\\d+); other events may only raise it. Read-only."""
import re, os, sys, subprocess, collections, json
V=os.path.dirname(os.path.abspath(__file__))
MAIN="/home/mischa/projects/PhysProof"
ENV=dict(os.environ,GIT_OPTIONAL_LOCKS="0")
T=subprocess.run(["git","-C",MAIN,"show","39e63df19:JOURNAL/activity.log"],capture_output=True,env=ENV).stdout
B=subprocess.run(["git","-C",MAIN,"show","93871365e:JOURNAL/activity.log"],capture_output=True,env=ENV).stdout
M=open(os.path.join(V,"dryrun/tree/JOURNAL/activity.log"),"rb").read()
snap=json.load(open(os.path.join(V,"dryrun/snapshot-main.json")))
D=open(os.path.join(MAIN,"JOURNAL/activity.log"),"rb").read()[:snap["files"]["JOURNAL/activity.log"]["bytes_used"]]
TS=re.compile(r"^\[(?P<time>\d{2}:\d{2}:\d{2})\]\s+(?P<type>\S+)\s*\|\s*(?P<target>[^|]*?)\s*\|\s*(?P<msg>.*)$")
SID=re.compile(r"session[_\s]+(\d+)",re.I)
def attribute(text):
    """returns list (per physical line, 1-based index-1) of session id carried at that line, and events"""
    cur=None; per=[]; events=[]
    lines=text.decode("utf-8","replace").splitlines()
    # first pass: events with joined continuation
    evs=[]; curev=None
    for i,l in enumerate(lines):
        m=TS.match(l.rstrip("\r"))
        if m:
            curev={"line":i+1,"type":m.group("type").strip(),"target":m.group("target").strip(),"msg":m.group("msg").strip(),"n":1}
            evs.append(curev)
        elif curev is not None:
            if l: curev["msg"]+="\n"+l
            curev["n"]+=1
        else:
            evs.append({"line":i+1,"type":None,"target":"","msg":"","n":1})
    out={}
    for e in evs:
        if e["type"] is not None:
            inf=None
            for blob in (e["target"],e["msg"]):
                mm=SID.search(blob)
                if mm: inf=int(mm.group(1)); break
            if e["type"]=="session_start":
                if inf is not None: cur=inf
            elif inf is not None and (cur is None or inf>=cur): cur=inf
        e["sid"]=cur
        for k in range(e["n"]): out[e["line"]+k]=cur
    return out,evs
nB=B.count(b"\n"); nT=T.count(b"\n"); nM=M.count(b"\n")
aT,eT=attribute(T); aM,eM=attribute(M); aD,eD=attribute(D)
same=all(aT[i]==aM[i] for i in range(1,nT+1))
print("Mac+BASE part (lines 1..%d): attribution identical in THEIRS2 and in MERGED: %s"%(nT,same))
c=collections.Counter(aM[i] for i in range(nB+1,nT+1)); print("Mac block lines by session:",dict(sorted(c.items(),key=lambda kv:str(kv[0]))))
c=collections.Counter(aM[i] for i in range(nT+1,nM+1)); print("local block lines by session (MERGED):",dict(sorted(c.items(),key=lambda kv:str(kv[0]))))
c=collections.Counter(aD[i] for i in range(nB+1,D.count(b"\n")+1)); print("local block lines by session (MAIN as is, before merge):",dict(sorted(c.items(),key=lambda kv:str(kv[0]))))
# events in merged attributed to 916 that are in the local block
loc916=[e for e in eM if e["line"]>nT and e["sid"]==916]
print("local-block EVENTS attributed to 916:",len(loc916)," by type:",dict(collections.Counter(e["type"] for e in loc916)))
for e in loc916:
    if e["type"] not in ("context","limits","vitals","emit_queued","queue_flush"):
        print("   line",e["line"],e["type"],"|",e["target"],"|",e["msg"][:110])
# session_start events in merged, with ids
ss=[(e["line"],e["target"],e["sid"]) for e in eM if e["type"]=="session_start"]
print("session_start events in MERGED from the Mac block on:",[x for x in ss if x[0]>nB])
# session_end events
se=[(e["line"],e["target"],e["sid"]) for e in eM if e["type"]=="session_end" and e["line"]>nB]
print("session_end events in MERGED from the Mac block on (line, target, attributed sid):",se)
# events by cognitive type in 917 window after last session_start
last_ss=max(l for l,_,_ in ss)
COG={'strategy','discovery','pivot','stuck','question','connection','pattern','translation','struggle','calibration','milestone','explain','insight','wrong','counterexample','axiom_alarm','difficulty_revision','hypothesis','eureka','note'}
win=[e for e in eM if e["line"]>last_ss]
print("last session_start in MERGED at line",last_ss,"; events after it:",len(win))
cc=collections.Counter(e["type"] for e in win if e["type"] in COG); print("  cognitive-type events after it:",dict(cc))
tn=[e for e in win if e["type"]=="note"]
print("  'note' events after it:",len(tn)," of which the leaked test text:",sum(1 for e in tn if "This is an actual test observation" in e["msg"]))
# any local line that a reader regex resolves to a Mac session number 913..916
for n in (913,914,915,916):
    hits=[e["line"] for e in eM if e["line"]>nT and e["type"] and any(re.search(r"session[_\s]+%d(?!\d)"%n,b,re.I) for b in (e["target"],e["msg"]))]
    print(f"local-block events whose target/message matches session[_\\s]+{n}:",hits)
# generate-auto-journal start_re and effort-session-audit / cross-session-digest / budget-capsule / meta-review forms
txt=M.decode("utf-8","replace").splitlines()
for n in (913,916,917):
    r1=re.compile(rf"session_start\s*\|\s*session_0*{n}\b")
    first=next((i+1 for i,l in enumerate(txt) if r1.search(l)),None)
    r2=re.compile(r"^\[[0-9:]+\] session_start \| session_(?P<num>\d+)")
    allb=[i+1 for i,l in enumerate(txt) if (m:=r2.match(l)) and int(m.group("num"))==n]
    print(f"session {n}: first 'session_start | session_{n}' line (generate-auto-journal): {first}; all SESSION_BOUND lines: {allb}")
