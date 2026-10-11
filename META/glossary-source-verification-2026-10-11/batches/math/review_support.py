"""Formatting and provenance helpers; reviews are individually authored after source reading."""
from pathlib import Path
import copy, hashlib, html, json, re

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
BASE='1b243a5077a9464ed7bb6b209b4407e67916832b'
MATHLIB_REV='0c154d67103f74be3a0f2c509f72ccbf5be9f2a7'
MATHLIB=Path('/home/mischa/.codex/worktrees/glossary-final-review/PhysProof/.lake/packages/mathlib')
BASELINE={e['id']:e for e in json.loads((HERE/'baseline.json').read_text())}

def ml(path,lines,supports):
    p=MATHLIB/path
    return {'path_or_url':f'https://github.com/leanprover-community/mathlib4/blob/{MATHLIB_REV}/{path}',
            'revision_or_access_date':'Git revision '+MATHLIB_REV,'sha256_if_local':hashlib.sha256(p.read_bytes()).hexdigest(),
            'lines_or_sections':lines,'supports':supports}

def local(path,lines,supports):
    return {'path_or_url':path,'revision_or_access_date':'Git revision '+BASE,
            'sha256_if_local':hashlib.sha256((ROOT/path).read_bytes()).hexdigest(),
            'lines_or_sections':lines,'supports':supports}

def web(url,sections,supports):
    return {'path_or_url':url,'revision_or_access_date':'accessed 2026-10-11',
            'sha256_if_local':None,'lines_or_sections':sections,'supports':supports}

def write(id,definition,limits,intuition,sources,findings,disposition='corrected-and-source-reviewed'):
    assert sources and id in BASELINE
    e=copy.deepcopy(BASELINE[id])
    def escape_math(s):
        return re.sub(r'\$([^$]+)\$',lambda m:'$'+html.escape(m[1],quote=False)+'$',s)
    e['html']=(f'<p class="entry-definition">{escape_math(definition)}</p>\n'
      f'<p class="entry-scope">{escape_math(limits)}</p>\n'
      f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">{escape_math(intuition)}</p></div></details><!--/P-->\n')
    urls=[s['path_or_url'] for s in sources]
    e['html']+='<p class="entry-references">Source review: '+', '.join(
      f'<a href="{html.escape(s)}" target="_blank" rel="noopener">{html.escape(s.rsplit("/",1)[-1])}</a>' if s.startswith('https://') else f'<code>{s}</code>' for s in urls)+'.</p>\n'
    e['review']={'date':'2026-10-11','source_revision':BASE,'source':urls[0],
      'sources':urls[1:],'scope':'Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.'}
    e['editorial_review']={'date':'2026-10-11','scope':'Full original definition and surrounding prose examined; corrected definition, scope and analogy reviewed together against the cited evidence.'}
    e['source_references']=urls
    result={'id':id,'entry':e,'evidence':{'sources':sources,'findings':findings,'disposition':disposition}}
    (HERE/'entries').mkdir(exist_ok=True)
    (HERE/'entries'/f'{id}.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    refresh()

def refresh():
    progress=json.loads((HERE/'progress.json').read_text())
    reviewed=[]; unresolved=[]
    for p in sorted((HERE/'entries').glob('*.json')):
        x=json.loads(p.read_text());(reviewed if x['entry']['review'] else unresolved).append(x['id'])
    progress.update(reviewed=reviewed,unresolved=unresolved,remaining=[i for i in BASELINE if i not in reviewed+unresolved])
    (HERE/'progress.json').write_text(json.dumps(progress,indent=2)+'\n')
