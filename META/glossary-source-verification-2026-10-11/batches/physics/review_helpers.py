"""Serialization helpers only; each review decision is authored explicitly in batches."""
import json,hashlib,copy,re,html
from pathlib import Path
ROOT=Path(__file__).resolve().parents[4]
BASE=Path(__file__).resolve().parent
REV="1b243a5077a9464ed7bb6b209b4407e67916832b"
ENTRIES={e["id"]:e for e in json.loads((BASE/"baseline.json").read_text())}
def local(path,section,supports):
    p=ROOT/path
    return {"path_or_url":path,"revision_or_access_date":"git commit "+REV,"sha256_if_local":hashlib.sha256(p.read_bytes()).hexdigest(),"lines_or_sections":section,"supports":supports}
def web(url,section,supports):
    return {"path_or_url":url,"revision_or_access_date":"accessed 2026-10-11","sha256_if_local":None,"lines_or_sections":section,"supports":supports}
def write(id,sources,findings,definition=None,analogy=None,example=None,extra=None):
    e=copy.deepcopy(ENTRIES[id])
    if definition is not None:
        e["html"]='<p class="entry-definition">'+definition+'</p>'
        if analogy:e["html"]+='\n<details><summary>Intuition and limits</summary><p class="plain-text">'+analogy+'</p></details>'
        if example:e["html"]+='\n<p><strong>Example.</strong> '+example+'</p>'
        if extra:e["html"]+='\n'+extra
    # Replace older generic Source-only links only when authored replacement was supplied.
    if definition is not None:
        for s in sources:
            href=s["path_or_url"]
            if not href.startswith("http"):href='https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/'+REV+'/item/'+href
            e["html"]+='\n<p><a href="'+html.escape(href,quote=True)+'" rel="noopener" target="_blank">Source: '+html.escape(s["path_or_url"])+ '</a></p>'
    e["review"]={"date":"2026-10-11","source_revision":REV,"source":sources[0]["path_or_url"]}
    e["source_references"]=list(dict.fromkeys(s["path_or_url"] for s in sources))
    result={"id":id,"entry":e,"evidence":{"sources":sources,"findings":findings,"disposition":"corrected-and-source-reviewed" if definition is not None else "source-reviewed-retained","verification_limit":"Source inspection, not a fresh kernel replay, axiom census, experimental replication or proof of empirical premises."}}
    out=BASE/"entries";out.mkdir(exist_ok=True)
    (out/(id+".json")).write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
def checkpoint(label):
    m=json.loads((BASE/"manifest.json").read_text());done=sorted(p.stem for p in (BASE/"entries").glob("*.json"))
    m["completed"]=done;m["pending"]=[i for i in m["entries"] if i not in done]
    (BASE/"manifest.json").write_text(json.dumps(m,indent=2)+'\n')
    checkpoints=BASE/"checkpoints";checkpoints.mkdir(exist_ok=True)
    (checkpoints/(label+".json")).write_text(json.dumps({"label":label,"completed_count":len(done),"pending_count":len(m["pending"]),"completed":done},indent=2)+'\n')
    print(f'{label}: {len(done)}/{m["total"]} reviewed')
