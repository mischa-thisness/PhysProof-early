from pathlib import Path
import hashlib,json,shutil,subprocess,sys,datetime
root=Path.cwd();meta=root/'META/scalar-joint-spectral-construction-2026-10-22'
seed=Path(sys.argv[1]);commit=sys.argv[2];modules=sys.argv[3:]
assert modules and not (root/'.lake').is_symlink()
record={'source_worktree':str(seed),'source_commit':commit,'copied_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'source_mtimes_preserved':[],'artifacts':{}}
for rel in modules:
 source=seed/rel;target=root/rel
 expected=subprocess.check_output(['git','show',commit+':'+rel])
 assert target.read_bytes()==source.read_bytes()==expected,rel
 shutil.copy2(source,target);record['source_mtimes_preserved'].append(rel)
 module=Path(rel).with_suffix('')
 for base in ['.lake/build/lib/lean','.lake/build/ir']:
  stem=seed/base/module
  for a in sorted(stem.parent.glob(stem.name+'.*')):
   if not a.is_file():continue
   dest=root/a.relative_to(seed);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(a,dest)
   record['artifacts'][str(a.relative_to(seed))]={'sha256':hashlib.sha256(a.read_bytes()).hexdigest(),'mtime_ns':a.stat().st_mtime_ns}
 assert (root/'.lake/build/lib/lean'/module.with_suffix('.olean')).is_file(),rel
p=meta/'reviewed-module-cache-copies.json';data=json.loads(p.read_text()) if p.exists() else [];data.append(record);p.write_text(json.dumps(data,indent=2)+'\n')
print('Copied exact reviewed sources and genuine incremental artifacts:',len(modules),'modules,',len(record['artifacts']),'artifacts')
