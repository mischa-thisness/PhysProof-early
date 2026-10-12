"""Validate complete batch and its in-memory baseline substitution; no canonical edits."""
from author import *
import collections,importlib.util
spec=importlib.util.spec_from_file_location('coverage', ROOT/'scripts/check-glossary-coverage.py')
g=importlib.util.module_from_spec(spec);spec.loader.exec_module(g)
records=[json.loads((OUT/'entries'/f'{id}.json').read_text()) for id in Q]
errors=[]; sources={}; seen=set()
for r in records:
    id=r['id'];e=r['entry'];v=r['evidence'];old=CAT[id]
    if id in seen: errors.append([id,'duplicate'])
    seen.add(id)
    if id!=e['id'] or not v['findings'] or not v['rationale'] or not v['sources']:errors.append([id,'schema'])
    if v['source_revision']!=REV:errors.append([id,'revision'])
    if any(e.get(k)!=old.get(k) for k in ['title','category','match_terms','code_terms']):errors.append([id,'unintended identity/matching change'])
    for x in v['sources']:
        uri=x['path_or_url'];h=x.get('sha256_if_local');loc=x['lines_or_sections']
        if not x['supports'] or not loc:errors.append([id,'empty evidence'])
        if uri not in sources:
            sources[uri]={k:x[k] for k in ['path_or_url','revision_or_access_date','sha256_if_local'] if k in x}
            if not h:continue
            if uri.startswith('https://github.com/leanprover/lean4/'):
                data=(LEAN/uri.split('/src/',1)[1]).read_bytes()
            elif uri.startswith('https://github.com/leanprover-community/mathlib4/'):
                data=(MATH/uri.split('/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/',1)[1]).read_bytes()
            else:
                data=(ROOT/uri).read_bytes()
                if data!=subprocess.check_output(['git','show',REV+':'+uri],cwd=ROOT):errors.append([id,uri,'differs from pinned revision'])
            if hashlib.sha256(data).hexdigest()!=h:errors.append([id,uri,'hash mismatch'])
        elif sources[uri].get('sha256_if_local')!=h:errors.append([id,uri,'inconsistent hash'])
updates={r['id']:r['entry'] for r in records}
merged=[updates.get(id,old) for id,old in CAT.items()]
base_audit=g.audit_entries(list(CAT.values()),ROOT)
merged_audit=g.audit_entries(merged,ROOT)
old_errors={json.dumps(e,sort_keys=True) for e in base_audit['errors']}
introduced=[e for e in merged_audit['errors'] if json.dumps(e,sort_keys=True) not in old_errors]
owned_errors=[e for e in merged_audit['errors'] if e.get('term') in Q]
validation={'baseline_revision':BASE,'source_revision':REV,'assigned_records':len(records),
 'unique_sources':len(sources),'unique_hashed_sources':sum('sha256_if_local' in x for x in sources.values()),
 'receipt_errors':errors,'introduced_structural_errors':introduced,'owned_structural_errors':owned_errors,
 'inherited_out_of_scope_errors':merged_audit['errors'],
 'inherited_error_explanation':'Nine entries from the unintegrated 624-entry baseline reference its glossary-resume source-review receipt, absent from this fresh-main worktree. The same 18 missing-reference diagnostics occur before this batch; none belongs to the 185 assigned entries.',
 'method':'In-memory substitution into frozen 624-entry baseline; canonical source unchanged. All local evidence hashes checked; repository bytes checked at the pinned source revision. External sources use access date and precise sections; installed Lean and pinned Mathlib sources include local hashes.',
 'pass':not errors and not introduced and not owned_errors and len(records)==185 and seen==set(Q)}
(OUT/'validation.json').write_text(json.dumps(validation,ensure_ascii=False,indent=2)+'\n')
now=datetime.datetime.now(datetime.timezone.utc).isoformat()
progress={'observed_at':now,'base':REV,'baseline':BASE,'assigned':185,'completed':len(records),'remaining':sorted(set(Q)-seen)}
(OUT/'progress.json').write_text(json.dumps(progress,indent=2)+'\n')
manifest={'schema_version':1,'batch':'project','task':'glossary-source-project-2026-10-11',
 'created_at':now,'baseline_revision':BASE,'source_revision':REV,
 'assigned_categories':['sec-vocab','sec-lean','sec-data','sec-ops','sec-graph'],
 'assigned_count':185,'completed_count':len(records),'counts_by_category':dict(sorted(collections.Counter(r['entry']['category']['id'] for r in records).items())),
 'counts_by_disposition':dict(sorted(collections.Counter(r['evidence']['disposition'] for r in records).items())),
 'unresolved_ids':[r['id'] for r in records if r['evidence']['disposition']=='unresolved'],
 'records':[{'id':id,'path':str((OUT/'entries'/f'{id}.json').relative_to(ROOT)),'sha256':hashlib.sha256((OUT/'entries'/f'{id}.json').read_bytes()).hexdigest()} for id in Q],
 'source_inventory':sorted(sources.values(),key=lambda x:x['path_or_url']),
 'validation':{'path':str((OUT/'validation.json').relative_to(ROOT)),'sha256':hashlib.sha256((OUT/'validation.json').read_bytes()).hexdigest(),'pass':validation['pass']},
 'method_limits':[
 'Direct comparison of definitions, scope, examples, analogies and visible illustration labels with cited primary source implementations, declarations or papers; not merely source-path existence.',
 'Source review is revision-scoped evidence. This batch does not claim an independent Lean rebuild, empirical replication, proof of universal semantic completeness or validation of philosophical interpretations.',
 'Installed Lean 4.30.0-rc1 source was read directly and hashed; the receipt does not assert independent byte-for-byte verification of its release distribution.',
 'The canonical glossary and production files are untouched. The integrator must apply these complete-entry replacements to the intended 624-entry baseline and rerun generation, interactions and freshness checks.',
 'Authored classifications and permanent-admission markers are described at their literal encoded strength; stronger source comments are not automatically endorsed.'
 ]}
(OUT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({k:validation[k] for k in ['assigned_records','unique_sources','unique_hashed_sources','receipt_errors','introduced_structural_errors','owned_structural_errors','pass']},indent=2))
assert validation['pass'],validation
