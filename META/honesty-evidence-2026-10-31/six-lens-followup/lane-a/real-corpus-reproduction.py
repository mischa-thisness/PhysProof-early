"""Resolver/legacy arithmetic control using retained measured inputs, not a current certificate.
Run from the owned worktree; writes only its lane-a output directory.
"""
import json,pathlib,subprocess,importlib.util,contextlib,io,sys,hashlib
from unittest.mock import patch
root=pathlib.Path.cwd();sys.path.insert(0,str(root/'scripts'));import _honesty_binding as h
out=root/'META/honesty-evidence-2026-10-31/six-lens-followup/lane-a'
cpath=root/'META/honesty-evidence-2026-10-31/census/production-attempt-3/.axiom-closure-census.json'
ppath=cpath.with_name('.axiom-closure-pure.json')
bpath=root/'META/honesty-evidence-2026-10-31/declarations/full-production-attempt-1/source-artifact-binding.json'
c=json.loads(cpath.read_text());p=json.loads(ppath.read_text());b=json.loads(bpath.read_text())
c['binding']=b
results={}
for label, source in [('legacy',subprocess.check_output(['git','show','8662eb646037bcf304b973d225dbe65f7fb7b19a:scripts/classify-proof-kind.py']).decode()), ('submitted',subprocess.check_output(['git','show','f18d00115603592a5d23ff82bf362d40da826ff4:scripts/classify-proof-kind.py']).decode()), ('fixed',(root/'scripts/classify-proof-kind.py').read_text())]:
 ns={'__file__':str(root/'scripts/classify-proof-kind.py'),'__name__':'control'};exec(compile(source,ns['__file__'],'exec'),ns)
 dbpath=out/(label+'-sorry-db.json');summary=out/(label+'-summary.json')
 dbpath.write_bytes(subprocess.check_output(['git','show','f18d00115603592a5d23ff82bf362d40da826ff4:.sorry-db']))
 ns['SORRY_DB']=str(dbpath);ns['SUMMARY_PATH']=str(summary);ns['ensure_fresh_reports']=lambda:[]
 original_load=ns['load_json']
 def controlled_load(path,default=None):
  return c if str(path)==ns['AXIOM_CENSUS_PATH'] else original_load(path,default)
 ns['load_json']=controlled_load
 if label in ('submitted','fixed'):ns['_load_census_evidence']=lambda:(c,p,{'current':True,'reasons':['SYNTHETIC status for resolver/control only']})
 else:ns['_census_disclosure']=lambda:(True,None,[])
 stream=io.StringIO()
 with patch('sys.argv',['classifier','--summary']),contextlib.redirect_stdout(stream),contextlib.redirect_stderr(stream):
  exitcode=ns['main']()
 (out/(label+'-classifier.log')).write_text(stream.getvalue())
 d=json.loads(summary.read_text());db=json.loads(dbpath.read_text())
 results[label]={'exitcode':exitcode,'headline_done':d['headline_done'],'honest_genuine_count':d['honest_genuine_count'],'counts':d['counts'],'stats_done':db['stats']['done'],'unverified_done_count':d.get('unverified_done_count'),'confirmed_headline_done':d.get('confirmed_headline_done')}
 if label=='fixed':
  unresolved=[e for e in db['sorrys'] if e.get('proof_kind') in ['genuine','specified','axiom_discharged'] and e.get('proof_evidence_status')=='unverified']
  results['unresolved']=[{k:e.get(k) for k in ['name','decl_name','file','line','proof_kind']} for e in unresolved]
assert results['legacy']['counts']==results['fixed']['counts']
assert results['legacy']['headline_done']==results['fixed']['headline_done']
assert results['legacy']['honest_genuine_count']==results['fixed']['honest_genuine_count']
results['scope']='Actual tracked sorry-db and recorded census, synthetic current flag solely to exercise arithmetic/name resolution. Not a freshness or source-rebuild receipt.'
results['inputs']={str(x.relative_to(root)):hashlib.sha256(x.read_bytes()).hexdigest() for x in [cpath,ppath,bpath]}
(out/'real-corpus-results.json').write_text(json.dumps(results,indent=2)+'\n')
print(json.dumps({k:v for k,v in results.items() if k not in ['inputs','unresolved']},indent=2))
