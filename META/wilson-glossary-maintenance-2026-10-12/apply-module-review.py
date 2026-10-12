from pathlib import Path
import json,hashlib,runpy,re
root=Path(__file__).resolve().parents[2];meta=Path(__file__).resolve().parent
rows=runpy.run_path(str(meta/'module-review-data.py'))['ROWS'];assert len(rows)==21
entries=json.loads((root/'dashboard/src/data/glossary-entries.json').read_text());ids={e['id'] for e in entries};result=[]
for name,anchors,terms,premises,findings,limits in rows:
 p=root/'PhysProof/Physics/QFT/Constructive'/(name+'.lean');ls=p.read_text().splitlines();found=[]
 for anchor in anchors.split():
  hits=[i+1 for i,l in enumerate(ls) if re.search(r'\b(?:def|theorem|abbrev) '+re.escape(anchor)+r'\b',l)]
  assert len(hits)==1,(name,anchor,hits)
  found.append({'declaration':anchor,'line':hits[0]})
 assert set(terms.split())<=ids
 result.append({'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'reviewed_sections':'Module documentation, selected actual definitions/theorem signatures, relevant proof route and endpoint controls; not an independent kernel replay.','anchors':found,'glossary_ids':terms.split(),'hypotheses':premises,'findings':findings,'limits_and_falsifiers':limits,'disposition':'conceptually-reviewed'})
(meta/'module-review.json').write_text(json.dumps({'base':'78bee2df6ca54f629b527875bab91db348977615','assigned_session':948,'scope':'All 21 inventory omissions reviewed individually; mapped concepts are authored reader requirements, not a completeness theorem.','modules':result},indent=2,ensure_ascii=False)+'\n')
f=root/'dashboard/src/data/glossary-coverage.json';m=json.loads(f.read_text());m['audited_on']='2026-10-12'
assert not(set(x['path'] for x in result)&set(m['module_inventory']))
m['module_inventory']=sorted(m['module_inventory']+[x['path'] for x in result])
d=m['source_domains']['PhysProof/Physics/QFT/Constructive'];d['terms']+=['correlation','conditional-expectation','heat-bath','stochastic-kernel','orthogonal-projection']
d['scope']='Actual finite-volume lattice configurations, normalized Wilson and activation laws, graph-based covariance decay, gauge transport, Gibbs response, block heat-bath kernels and conditional-expectation/L2/tower identities. The mapped vocabulary is reviewed against 21 added modules in META/wilson-glossary-maintenance-2026-10-12/module-review.json; infinite-volume, continuum, mixing and mass-gap obligations remain distinct.'
f.write_text(json.dumps(m,ensure_ascii=False,indent=2)+'\n')
f=root/'dashboard/src/html/glossary-template.html';s=f.read_text();needle='<div class="changelog-cards" id="changelog">';assert s.count(needle)==1
card='''
<article class="cl-card"><header class="cl-head"><span class="cl-tag">Session 948 · Codex</span><span class="cl-when">2026-10-12 · Wilson source review</span></header><div class="cl-body"><p><strong>Conditioning and resampling.</strong> Added <a href="#conditional-expectation">conditional expectation</a> and <a href="#heat-bath">heat bath</a>, and explicit <a href="#correlation">covariance</a> matching. Reviewed the finite-volume Wilson construction through nested block averages, retaining the distinction between an averaged observable and a stationary random sample. Renewed sixteen local source reviews after inspecting their source changes, with an explicit surjectivity correction in the <a href="#unitary-operator">antiunitary description</a>. These are source and reader-interface reviews, not new proof, continuum or mixing claims.</p></div></article>'''
f.write_text(s.replace(needle,needle+card))
# Tighten draft source locators to the exact exported control names.
f=root/'dashboard/src/data/glossary-entries.json';es=json.loads(f.read_text())
for e in es:
 if e['id'] not in ['conditional-expectation','heat-bath']:continue
 p=root/e['review']['receipt']['path'];s=p.read_text().replace('retained_origin_variance','proper_block_retains_variance').replace('whole_block_openPath_control','killed_openPath_variance');p.write_text(s);e['review']['receipt']['sha256']=hashlib.sha256(p.read_bytes()).hexdigest()
f.write_text(json.dumps(es,ensure_ascii=False,indent=2)+'\n')
p=meta/'author-reviews.py';s=p.read_text().replace('retained_origin_variance','proper_block_retains_variance').replace('whole_block_openPath_control','killed_openPath_variance');p.write_text(s)
print('Authored conceptual reviews and inventory additions: 21; two terms, five domain mappings, sixteen individual review renewals.')
