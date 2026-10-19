import hashlib, json, pathlib, shutil, subprocess, tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
OUT=ROOT/'META/axiom-surface-receipt-2026-10-18/scratch'
OUT.mkdir(parents=True,exist_ok=True)
SCRIPT=ROOT/'scripts/build-surface-receipt.mjs'
REL='META/validation-batch-publication-2026-10-13/full-build-final.json'
LOG='META/app-current-2026-10-13/full-build.log'
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def put(p,s):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(s)
def setup(root):
    (root/'scripts').mkdir(parents=True)
    shutil.copyfile(SCRIPT,root/'scripts/build-surface-receipt.mjs')
    (root/'dashboard/src/lib').mkdir(parents=True)
    for name,text in {'PhysProof/Example.lean':'theorem example : True := trivial\n','PhysProof.lean':'import PhysProof.Example\n','lakefile.toml':'name = "PhysProof"\n','lake-manifest.json':'{}\n','lean-toolchain':'leanprover/lean4:v4.25.0\n',LOG:'Build completed successfully (2 jobs).\n'}.items(): put(root/name,text)
    r={'schema_version':1,'checked_at':'2026-10-13T19:49:05+00:00','revision':'1'*40,'exit_code':0,'scope':'Full wrapper build; no independent kernel replay claimed.','jobs':2,'log':LOG,'log_sha256':digest(root/LOG),'inputs':{p:digest(root/p) for p in ['PhysProof/Example.lean','PhysProof.lean','lakefile.toml','lake-manifest.json','lean-toolchain']}}
    return r

def mutate(name, root, r):
    if name=='valid': pass
    elif name=='non_lean_file': put(root/'PhysProof/notes.txt','not part of Lean closure')
    elif name=='empty_inputs': r['inputs']={}
    elif name=='missing_inputs': del r['inputs']
    elif name=='array_inputs': r['inputs']=[]
    elif name=='omit_source': del r['inputs']['PhysProof/Example.lean']
    elif name=='extra_input': r['inputs']['extra.txt']='0'*64
    elif name=='added_source': put(root/'PhysProof/New.lean','def newSource := 1\n')
    elif name=='deleted_source': (root/'PhysProof/Example.lean').unlink()
    elif name=='changed_source': put(root/'PhysProof/Example.lean','def changed := 2\n')
    elif name=='changed_root': put(root/'PhysProof.lean','-- changed root\n')
    elif name=='changed_config': put(root/'lakefile.toml','name = "changed"\n')
    elif name=='changed_manifest': put(root/'lake-manifest.json','{"packages":[]}\n')
    elif name=='changed_toolchain': put(root/'lean-toolchain','changed\n')
    elif name=='added_config': put(root/'lakefile.lean','import Lake\n')
    elif name=='missing_config': (root/'lakefile.toml').unlink()
    elif name=='empty_source_tree':
        (root/'PhysProof/Example.lean').unlink(); del r['inputs']['PhysProof/Example.lean']
    elif name=='invalid_hash': r['inputs']['PhysProof/Example.lean']='invalid'
    elif name=='missing_log': (root/LOG).unlink()
    elif name=='changed_log': put(root/LOG,'different log\n')
    elif name=='missing_log_hash': del r['log_sha256']
    elif name=='empty_log': put(root/LOG,''); r['log_sha256']=digest(root/LOG)
    elif name=='failed_log': put(root/LOG,'Build failed.\n'); r['log_sha256']=digest(root/LOG)
    elif name=='wrong_jobs': r['jobs']=3
    elif name=='nonzero_exit': r['exit_code']=1
    elif name=='string_exit': r['exit_code']='0'
    elif name=='invalid_date': r['checked_at']='not a date'
    elif name=='invalid_revision': r['revision']='main'
    elif name=='empty_scope': r['scope']='  '
    elif name=='wrong_schema': r['schema_version']=2
    elif name=='unsafe_log_path': r['log']='../outside.log'
    elif name=='absolute_log_path': r['log']=str(root/LOG)
    elif name=='symlink_source':
        (root/'PhysProof/Example.lean').rename(root/'example-target'); (root/'PhysProof/Example.lean').symlink_to(root/'example-target')
    elif name=='symlink_log_parent':
        (root/'META/app-current-2026-10-13').rename(root/'receipt-target'); (root/'META/app-current-2026-10-13').symlink_to(root/'receipt-target',target_is_directory=True)
    elif name in {'missing_receipt','invalid_json','null_receipt','array_receipt'}: pass
    else: raise AssertionError(name)

names=['valid','non_lean_file','empty_inputs','missing_inputs','array_inputs','omit_source','extra_input','added_source','deleted_source','changed_source','changed_root','changed_config','changed_manifest','changed_toolchain','added_config','missing_config','empty_source_tree','invalid_hash','missing_log','changed_log','missing_log_hash','empty_log','failed_log','wrong_jobs','nonzero_exit','string_exit','invalid_date','invalid_revision','empty_scope','wrong_schema','unsafe_log_path','absolute_log_path','symlink_source','symlink_log_parent','missing_receipt','invalid_json','null_receipt','array_receipt']
results=[]
with tempfile.TemporaryDirectory(prefix='surface-receipt-fixtures-',dir=OUT) as scratch:
    for name in names:
        root=pathlib.Path(scratch)/name
        r=setup(root)
        mutate(name,root,r)
        if name!='missing_receipt':
            text={'invalid_json':'{broken','null_receipt':'null','array_receipt':'[]'}.get(name,json.dumps(r))
            put(root/REL,text)
        expected=name in {'valid','non_lean_file'}
        check=subprocess.run(['node','scripts/build-surface-receipt.mjs','--check'],cwd=root,capture_output=True,text=True)
        data=json.loads(check.stdout)
        assert data['verified']==expected and check.returncode==(0 if expected else 1),(name,check)
        assert not (root/'dashboard/src/lib/surface-receipt.js').exists(),name
        build=subprocess.run(['node','scripts/build-surface-receipt.mjs'],cwd=root,capture_output=True,text=True)
        assert build.returncode==0,(name,build)
        generated=(root/'dashboard/src/lib/surface-receipt.js').read_text()
        exported=json.loads(generated.split('export const SURFACE_RECEIPT = ',1)[1].rstrip(' ;\n'))
        assert exported==data,(name,exported,data)
        if expected: assert data['scope']==r['scope'],name
        else: assert data['scope'].startswith('Verification unavailable:'),name
        results.append({'case':name,'expected_verified':expected,'check_exit':check.returncode,'generated_verified':exported['verified'],'scope':data['scope'],'pass':True})
receipt={'source':str(SCRIPT),'source_sha256':digest(SCRIPT),'cases':len(results),'passed':len(results),'read_only_check_and_default_generation_tested':True,'repository_generated_file_not_mutated':True,'results':results}
(OUT/'surface-receipt-fixture-results.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps({k:v for k,v in receipt.items() if k!='results'},indent=2))
