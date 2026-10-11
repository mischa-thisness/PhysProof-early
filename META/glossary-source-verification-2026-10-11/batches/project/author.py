"""Build per-entry review records from explicitly authored dispositions."""
import copy,hashlib,json,pathlib,subprocess,re,datetime
ROOT=pathlib.Path(__file__).resolve().parents[4]
OUT=pathlib.Path(__file__).resolve().parent
BASE="4aa3d046db74ae1f0c6d377a11b331bb6dac66e4"
REV="1b243a5077a9464ed7bb6b209b4407e67916832b"
LEAN=pathlib.Path("/home/mischa/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/src/lean")
MATH=pathlib.Path("/home/mischa/.codex/worktrees/glossary-final-review/PhysProof/.lake/packages/mathlib")
CAT={e["id"]:e for e in json.loads(subprocess.check_output(["git","show",BASE+":dashboard/src/data/glossary-entries.json"],cwd=ROOT))}
Q=json.loads((OUT/"queue.json").read_text())["ids"]
def source(path,loc,supports):
    path=str(path)
    if path.startswith("lean:"):
        rel=path[5:]; actual=LEAN/rel; uri="https://github.com/leanprover/lean4/blob/v4.30.0-rc1/src/"+rel; rev="leanprover/lean4 v4.30.0-rc1 (installed source)"
    elif path.startswith("math:"):
        rel=path[5:]; actual=MATH/rel; uri="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/"+rel;rev="Git revision 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7"
    elif path.startswith("https://"):
        return {"path_or_url":path,"revision_or_access_date":"2026-10-11","lines_or_sections":loc,"supports":supports}
    else: actual=ROOT/path; uri=path;rev="Git revision "+REV
    return {"path_or_url":uri,"revision_or_access_date":rev,"sha256_if_local":hashlib.sha256(actual.read_bytes()).hexdigest(),"lines_or_sections":loc,"supports":supports}
def review(id,sources,rationale,paragraphs=None,findings=None,unresolved=False):
    assert id in Q,id
    e=copy.deepcopy(CAT[id])
    if paragraphs:
        svgs=re.findall(r"<svg\b.*?</svg>",e["html"],re.S)
        e["html"]=("\n".join(svgs)+"\n" if svgs else "")+"\n".join('<p class="entry-definition">'+p+'</p>' if n==0 else '<p>'+p+'</p>' for n,p in enumerate(paragraphs))
    findings=findings or ["Confirmed: "+rationale]
    e["review"]=None if unresolved else {"date":"2026-10-11","source_revision":REV,"source":sources[0]["path_or_url"],"sources":[s["path_or_url"] for s in sources],"scope":rationale}
    e["editorial_review"]={"date":"2026-10-11","scope":"Full definition, scope, example, analogy and visible illustration labels compared with the cited sources; "+rationale}
    rec={"id":id,"entry":e,"evidence":{"sources":sources,"findings":findings,"disposition":"unresolved" if unresolved else ("corrected-source-verified" if paragraphs else "source-verified"),"rationale":rationale,"baseline_revision":BASE,"source_revision":REV}}
    (OUT/"entries").mkdir(exist_ok=True)
    (OUT/"entries"/(id+".json")).write_text(json.dumps(rec,ensure_ascii=False,indent=2)+"\n")
    return id
