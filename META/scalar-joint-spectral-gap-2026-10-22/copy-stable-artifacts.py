"""Copy only parent-confirmed immutable compiled module facets, never live Scalar artifacts."""
import datetime,hashlib,json,subprocess
from pathlib import Path
root=Path.cwd(); parent=Path('/home/mischa/.codex/worktrees/scalar-joint-spectral-construction/PhysProof')
meta=root/'META/scalar-joint-spectral-gap-2026-10-22'
modules=['Physics/QFT/FreeField/ScalarJointSpectralConstruction','Physics/QFT/FreeField/MassShellSpectrum','Analysis/UnboundedOperator/MeasurableMapPVMOnL2','Analysis/UnboundedOperator/BorelPVMInvariantSubspace','Analysis/SpectralTheory/BorelPVM4SubspaceInvariance','Analysis/SpectralTheory/BorelPVMIsometricCompression','Analysis/SpectralTheory/DirectSumBorelPVM','Analysis/SpectralTheory/DirectSumBorelCalculus']
def item(p):return {'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'size':p.stat().st_size,'mtime_ns':p.stat().st_mtime_ns}
sources={}; paths=[]
for mod in modules:
 rel=Path('PhysProof')/(mod+'.lean');a=parent/rel;b=root/rel
 sources[str(rel)]={'source':item(a),'destination':item(b)}
 assert a.read_bytes()==b.read_bytes()==subprocess.check_output(['git','show',f'76ac6dfda0b45013ab67b0175f1d5df76c814844:{rel}'],cwd=root)
 for prefix in ['.lake/build/lib/lean/PhysProof','.lake/build/ir/PhysProof']:
  stem=parent/prefix/mod
  paths.extend(p for p in stem.parent.glob(stem.name+'.*') if p.is_file())
before={str(p.relative_to(parent)):item(p) for p in paths}
for p in paths:
 dst=root/p.relative_to(parent);dst.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(['cp','-a','--reflink=always',str(p),str(dst)],check=True)
after={str(p.relative_to(parent)):item(p) for p in paths}
dest={rel:item(root/rel) for rel in before}
assert before==after==dest
assert all(item(parent/rel)==v['source'] and item(root/rel)==v['destination'] for rel,v in sources.items())
rec={'recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'dependency':'76ac6dfda0b45013ab67b0175f1d5df76c814844','parent_confirmation':'Root explicitly confirmed these eight modules completed before build03; build05 only compiles ScalarField and replays these modules.','seed_cache':'Stopped symmetric-l2-realization private cache, cp -a --reflink=always','source_input_content_equivalent':True,'source_files_not_copied_or_modified':True,'artifact_count':len(before),'artifacts_unchanged_during_copy':True,'destination_bytes_and_actual_metadata_match':True,'source_files':sources,'artifacts':before}
(meta/'cache-lineage.json').write_text(json.dumps(rec,indent=2)+'\n')
print('copied stable facets',len(before),'all hashes/metadata unchanged')
